// One quoted dispute and its optional 100-day bonus. Native flat raises persist.
::NarrativeExpansion.CompanyPay <- {
    Prefix="NE081.Pay.",
    function critical(bro){return bro.isGuest() || bro.getFlags().get("IsPlayerCharacter")==true || bro.getSkills().hasSkill("trait.player");},
    function rows(){local out=[],N=::NarrativeExpansion;
        foreach(bro in N.Scenes.roster())if(bro.getDailyCost()>0)out.push({Actor=bro,UID=N.Scenes.uid(bro),Pay=bro.getDailyCost(),
            Intrinsic=bro.getCurrentProperties().DailyWage,Base=bro.getBaseProperties().DailyWage,Level=bro.getLevel(),Days=bro.getDaysWithCompany(),Critical=this.critical(bro)});
        return out;
    },
    function comparison(){return ::NarrativeExpansion.CompanyLedger.comparison(this.rows());},
    function allowed(){return !::World.Retinue.hasFollower("follower.paymaster") && ::World.Assets.getOrigin().getID()!="scenario.manhunters";},
    function recipients(rows,high=null){local out=[];foreach(row in rows)if(high==null || row.UID!=high)out.push(row);return out;},
    function leavers(rows){local pool=[];foreach(row in rows)if(!row.Critical)pool.push(row);
        pool.sort(function(a,b){return a.Pay<b.Pay ? -1:a.Pay>b.Pay ? 1:a.UID<b.UID ? -1:a.UID>b.UID ? 1:0;});
        if(pool.len()<2)return [];pool.resize(2);return pool;
    },
    function when(ctx){
        if(!this.allowed())return false;
        local N=::NarrativeExpansion,flags=::World.Flags,key=N.CompanyScenes.key(ctx);
        if(key=="different_pay"){
            if(flags.get(this.Prefix+"Closed")==true || N.Scenes.roster().len()<8)return false;
            local rows=this.rows(),pair=N.CompanyLedger.comparison(rows);return rows.len()>=6 && pair!=null && this.leavers(this.recipients(rows,pair.High.UID)).len()==2;
        }
        if(flags.get(this.Prefix+"Active")!=true || ::World.getTime().Days<N.SceneLedger.integer(flags,this.Prefix+"DueDay"))return false;
        local retained=0,serial=flags.get(this.Prefix+"BonusSerial");
        foreach(bro in N.Scenes.roster())if(bro.getDailyCost()>0 && bro.getFlags().get(this.Prefix+"BonusCohort")==serial)retained++;
        return retained>=3;
    },
    function quotePrefix(ctx){return ::NarrativeExpansion.CompanyScenes.prefix(ctx)+"Quote.";},
    function prepare(ctx){
        local N=::NarrativeExpansion,F=::World.Flags,p=this.quotePrefix(ctx),count=N.SceneLedger.integer(F,N.CompanyScenes.prefix(ctx)+"Count");
        if(F.get(p+"Count")!=count){
            local rows=this.rows(),main=N.CompanyScenes.key(ctx)=="different_pay",pair=main ? N.CompanyLedger.comparison(rows):null;
            if(main && pair==null)throw "No same-level wage disparity";
            local recipients=this.recipients(rows,main ? pair.High.UID:null),leavers=this.leavers(recipients),wages=[];
            F.set(p+"High",main ? pair.High.UID:0);F.set(p+"Low",main ? pair.Low.UID:0);
            if(main)foreach(field in ["Pay","Intrinsic","Base","Level"])F.set(p+"High"+field,pair.High[field]);
            F.set(p+"Rows",recipients.len());F.set(p+"Roll",::Math.rand(0,99));
            foreach(i,row in recipients){foreach(field in ["UID","Pay","Intrinsic","Base","Level"])F.set(p+i+"."+field,row[field]);wages.push(row.Pay);}
            F.set(p+"Bonus",N.CompanyLedger.bonus(wages));
            for(local i=0;i<2;i++)F.set(p+"Leave"+i,leavers.len()>i ? leavers[i].UID:0);
            F.set(p+"Count",count);
        }
        local names=ctx.nativeEvent.m.NESceneNames;
        names.bonus_cost <- F.get(p+"Bonus").tostring();
        foreach(field in ["High","Low","Leave0","Leave1"]){local bro=N.Scenes.actor(F.get(p+field));
            names[field.tolower()] <- bro==null ? "a company man":bro.getNameOnly();
            if((field=="High" || field=="Low") && bro!=null)names[field.tolower()+"_pay"] <- format("%.1f",bro.getDailyCost());
        }
        local bill=0.0,newBill=0.0;foreach(row in this.read(ctx)){bill+=row.Pay;newBill+=row.Pay+N.CompanyLedger.increment(row.Intrinsic,30)*(row.Pay/row.Intrinsic);}
        names.old_bill <- format("%.1f",bill);names.new_bill <- format("%.1f",newBill);
    },
    function read(ctx){local N=::NarrativeExpansion,F=::World.Flags,p=this.quotePrefix(ctx),out=[],count=F.get(p+"Rows");
        if(typeof count!="integer" || count<1 || count>64)throw "Invalid wage quote size";
        for(local i=0;i<count;i++){local row={};foreach(field in ["UID","Pay","Intrinsic","Base","Level"])row[field] <- F.get(p+i+"."+field);
            row.Actor <- N.Scenes.actor(row.UID);if(row.Actor==null)throw "A wage recipient left the quoted roster";out.push(row);}
        return out;
    },
    function outcome(ctx,row,choice,text){local N=::NarrativeExpansion,count=N.SceneLedger.integer(::World.Flags,N.CompanyScenes.prefix(ctx)+"Count");
        return {Event=N.ID+":pay",Choice=N.ID+":"+choice.tolower(),Instance=N.ID+":pay."+(N.CompanyScenes.key(ctx)=="different_pay" ? "main":"bonus"+count),
            Title=ctx.nativeEvent.m.NEDefinition.Title,Text=text,Participants=[],Item=""};
    },
    function canBonus(ctx){local amount=::World.Flags.get(this.quotePrefix(ctx)+"Bonus");
        if(typeof amount!="integer" || amount<=0)return false;
        try{::NarrativeExpansion.SceneSafety.checkMoney({Money=::World.Assets.getMoney()},-amount);}catch(e){return false;}
        return true;
    },
    function canRefuse(ctx){local N=::NarrativeExpansion,F=::World.Flags,p=this.quotePrefix(ctx),slots=0;
        for(local i=0;i<2;i++){local bro=N.Scenes.actor(F.get(p+"Leave"+i));if(bro==null || this.critical(bro))return false;
            foreach(item in bro.getItems().getAllItems())if(item!=null && item!=-1)slots++;
            local handle=N.Extension.capture(bro),row={UID=N.Scenes.uid(bro)};
            if(handle==null || !N.Extension.canObserveDeparture(handle,this.outcome(ctx,row,"refused","Left after the captain refused the company's wage demand.")))return false;
        }
        return ::World.Assets.getStash().getNumberOfEmptySlots()>=slots && N.Scenes.roster().len()>2;
    },
    function negotiation(ctx,percent){return ::NarrativeExpansion.CompanyLedger.negotiation(percent,::World.Flags.get(this.quotePrefix(ctx)+"Roll"));},
    function prompt(ctx,screen){
        local N=::NarrativeExpansion,step=ctx.nativeEvent.m.NESceneStep,percent=step=="Twenty" ? 20:step=="Ten" ? 10:step=="Zero" ? 0:null;
        if(percent!=null){local success=this.negotiation(ctx,percent);
            screen.Text+="\n\n"+(success ? "The spokesman counts the figures again, then folds his hands. He will carry this agreement back to the fire.":"He shakes his head. 'Thirty. You heard us the first time.' The men behind him have stopped pretending not to listen.");
            foreach(option in screen.Options)option.Text=success ? "Then "+percent+" percent. Put it in the book.":"Then thirty percent.";
        }else foreach(option in screen.Options)if(option.getResult(ctx.nativeEvent)=="Bonus")option.Text="Pay "+ctx.nativeEvent.m.NESceneNames.bonus_cost+" crowns now: five days' wages.";
    },
    function choice(ctx,choice){
        local N=::NarrativeExpansion,S=N.SceneSafety,F=::World.Flags,p=this.quotePrefix(ctx),main=N.CompanyScenes.key(ctx)=="different_pay";
        S.checkCampaign(ctx.sceneEvent);if(!this.when(ctx))throw "The pay request no longer qualifies";
        local rows=this.read(ctx),percent=0,mood=0.0,bonus=choice=="Bonus",refuse=choice=="Refuse",failed=false;
        if(choice=="Thirty"){percent=30;mood=0.25;}
        else if(choice=="SettleTwenty" || choice=="SettleTen" || choice=="SettleZero"){
            percent=choice=="SettleTwenty" ? 20:choice=="SettleTen" ? 10:0;
            failed=!this.negotiation(ctx,percent);if(failed){percent=30;mood=-0.50;}else mood=percent==20 ? 0.15:percent==10 ? 0.10:-0.10;
        }else if(choice=="Permanent"){percent=10;mood=0.15;}
        else if(bonus)mood=main ? 0.35:0.25;
        else if(!refuse)throw "Unknown pay settlement";
        if(main){
            local high=N.Scenes.actor(F.get(p+"High"));if(high==null)throw "The named comparator left";
            local highest=null;foreach(row in this.rows())if(row.UID==F.get(p+"High"))highest=row;
            if(highest==null)throw "The named comparator is no longer paid";
            foreach(field in ["Pay","Intrinsic","Base","Level"])if(highest[field]!=F.get(p+"High"+field))throw "The comparator wage or level changed";
            if(this.rows().len()!=rows.len()+1)throw "The quoted payroll membership changed";
            if(refuse)rows.push(highest);
        }else if(this.rows().len()!=rows.len())throw "The bonus payroll membership changed";
        if(bonus && !this.canBonus(ctx))throw "The quoted bonus is no longer affordable";
        if(main && refuse && !this.canRefuse(ctx))throw "The two departures cannot be safely completed";
        local plans=[],description=bonus ? "Accepted five days of wages as a single company bonus; the daily rate stayed unchanged."
            : refuse ? "The captain refused the company's pay demand.":"Agreed to a permanent flat wage raise calculated as "+percent+" percent of the then-current wage.";
        foreach(row in rows){
            if(row.Actor.getLevel()!=row.Level || row.Actor.getDailyCost()!=row.Pay || row.Actor.getCurrentProperties().DailyWage!=row.Intrinsic || row.Actor.getBaseProperties().DailyWage!=row.Base)throw "The quoted wage or level changed";
            local delta=N.CompanyLedger.increment(row.Intrinsic,percent);if(row.Base+delta>32767)throw "Native permanent wage would overflow";
            local handle=N.Extension.capture(row.Actor),outcome=this.outcome(ctx,row,choice,description);
            if(handle==null || !N.Extension.canRecordOutcomes(handle,[outcome]))throw "A wage recipient cannot retain the settlement memory";
            plans.push({Row=row,Delta=delta,Handle=handle,Outcome=outcome});
        }
        S.checkCampaign(ctx.sceneEvent);
        if(F.get(p+"Started")==F.get(p+"Count"))throw "The pay settlement was already started";
        F.set(p+"Started",F.get(p+"Count"));
        if(bonus){local expected=::World.Assets.getMoney()-F.get(p+"Bonus");::World.Assets.addMoney(-F.get(p+"Bonus"));S.checkCampaign(ctx.sceneEvent);
            if(::World.Assets.getMoney()!=expected)throw "Company bonus did not complete exactly";}
        if(main && refuse){
            for(local i=0;i<2;i++){
                local bro=N.Scenes.actor(F.get(p+"Leave"+i)),handle=N.Extension.capture(bro),outcome=this.outcome(ctx,{UID=N.Scenes.uid(bro)},"refused","Left after the captain refused the company's wage demand.");
                if(!N.Extension.observeDeparture(handle,outcome,function(){
                    S.checkCampaign(ctx.sceneEvent);bro.getItems().transferToStash(::World.Assets.getStash());S.checkCampaign(ctx.sceneEvent);
                    ::World.getPlayerRoster().remove(bro);S.checkCampaign(ctx.sceneEvent);
                }))throw "A native wage departure was not verified";
                // Removed actors are absent from postflight's required live targets.
                foreach(role,actor in ctx.actors)if(actor==bro && role in ctx.sceneTargets)delete ctx.sceneTargets[role];
            }
        }
        foreach(plan in plans){
            S.checkCampaign(ctx.sceneEvent);local bro=plan.Row.Actor;if(!S.active(bro))continue;
            if(N.Extension.resolve(plan.Handle)!=bro)throw "Wage recipient identity changed";
            if(plan.Delta>0){bro.getBaseProperties().DailyWage+=plan.Delta;bro.getSkills().update();}
            if(refuse){if(main)bro.worsenMood(::Math.maxf(0,bro.getMood()-0.50),"The captain refused the company's wage demand");else bro.worsenMood(1.0,"Another company bonus was refused");}
            else N.CompanyScenes.changeMood(bro,mood,failed ? "Negotiations failed before the company got its pay raise":bonus ? "Received a company bonus":"Settled the company's pay dispute");
            if(!N.Extension.recordOutcome(plan.Handle,plan.Outcome))throw "The wage settlement memory was refused";
            N.BB.notice(ctx.sceneScreen,"ui/icons/asset_money.png",bro.getName()+": "+format("%.1f",bro.getDailyCost())+" crowns per day.");
        }
        S.checkCampaign(ctx.sceneEvent);
        if(main)F.set(this.Prefix+"Closed",true);
        F.set(this.Prefix+"Active",bonus);
        if(bonus){local serial=N.SceneLedger.integer(F,this.Prefix+"BonusSerial")+1;F.set(this.Prefix+"BonusSerial",serial);F.set(this.Prefix+"DueDay",::World.getTime().Days+100);
            foreach(row in rows)if(S.active(row.Actor))row.Actor.getFlags().set(this.Prefix+"BonusCohort",serial);
        }
        ctx.sceneScreen.Text+="\n\n"+(refuse ? (main ? "Two men leave their company equipment beside the wagon and take the road. The remaining men eat in a silence that promises trouble.":"The spokesman takes back an empty purse. Nobody mistakes the answer this time.")
            : bonus ? "The coins buy another season of peace. No daily wage has changed.":"The agreement is entered in the book: "+percent+" percent calculated now, added permanently in crowns. Future level increases follow their ordinary rate.");
        if(failed)ctx.sceneScreen.Text+=" The failed offer has left the men resentful despite their thirty percent.";
    }
};
