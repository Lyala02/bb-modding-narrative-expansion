// Named escape hatches referenced by JSON; keep exceptional mechanics in reviewed code.
::NarrativeExpansion.Custom <- {
    function PersonalWhen(ctx){return ::NarrativeExpansion.PersonalLives.when(ctx);},
    function PersonalPrepare(ctx){return ::NarrativeExpansion.PersonalLives.prepare(ctx);},
    function PersonalPreflight(ctx,choice){return ::NarrativeExpansion.PersonalLives.preflight(ctx,choice);},
    function PersonalPrompt(ctx,screen){return ::NarrativeExpansion.PersonalLives.prompt(ctx,screen);},
    function PersonalChoice(ctx,choice){return ::NarrativeExpansion.PersonalLives.choice(ctx,choice);},
    function PersonalResult(ctx,choice){return ::NarrativeExpansion.PersonalLives.result(ctx,choice);},
    function PersonalSubject(ctx,bro){return ::NarrativeExpansion.PersonalLives.subject(ctx,bro);},
    function CompanyLivesWhen(ctx){return ::NarrativeExpansion.CompanyLives.when(ctx);},
    function CompanyLivesPrepare(ctx){return ::NarrativeExpansion.CompanyLives.prepare(ctx);},
    function CompanyLivesPreflight(ctx,choice){return ::NarrativeExpansion.CompanyLives.preflight(ctx,choice);},
    function CompanyLivesPrompt(ctx,screen){return ::NarrativeExpansion.CompanyLives.prompt(ctx,screen);},
    function CompanyLivesChoice(ctx,choice){return ::NarrativeExpansion.CompanyLives.choice(ctx,choice);},
    function CompanyLivesResult(ctx,choice){return ::NarrativeExpansion.CompanyLives.result(ctx,choice);},
    function CompanyLivesExperience(ctx){return ::NarrativeExpansion.CompanyLives.experience(ctx);},
    function RivalWhen(ctx) { return ::NarrativeExpansion.ObservedRivals.when(ctx); },
    function RivalPrepare(ctx) { ::NarrativeExpansion.ObservedRivals.prepare(ctx); },
    function RivalPreflight(ctx, choice) { ::NarrativeExpansion.ObservedRivals.preflight(ctx,choice); },
    function RivalChoice(ctx, choice) { ::NarrativeExpansion.ObservedRivals.choice(ctx,choice); },
    function RivalResult(ctx, choice) { ::NarrativeExpansion.ObservedRivals.render(ctx,choice); },
    function PilotWhen(ctx) { return ::NarrativeExpansion.CrossModPilots.when(ctx); },
    function PilotPrepare(ctx) { ::NarrativeExpansion.CrossModPilots.prepare(ctx); },
    function PilotPreflight(ctx, choice) { ::NarrativeExpansion.CrossModPilots.preflight(ctx,choice); },
    function PilotPrompt(ctx, screen) { ::NarrativeExpansion.CrossModPilots.prompt(ctx,screen); },
    function PilotChoice(ctx, choice) { ::NarrativeExpansion.CrossModPilots.choice(ctx,choice); },
    function PilotResult(ctx, choice) { ::NarrativeExpansion.CrossModPilots.render(ctx,choice); },
    function CompanyWhen(ctx) { return ::NarrativeExpansion.CompanyScenes.when(ctx); },
    function CompanyPrepare(ctx) { ::NarrativeExpansion.CompanyScenes.prepare(ctx); },
    function CompanyPreflight(ctx, choice) { ::NarrativeExpansion.CompanyScenes.preflight(ctx,choice); },
    function CompanyChoice(ctx, choice) { ::NarrativeExpansion.CompanyScenes.choice(ctx,choice); },
    function GlorySubject(ctx, bro) { return ::NarrativeExpansion.CompanyScenes.proof(ctx,bro,"glory")!=null; },
    function SurvivalSubject(ctx, bro) { return ::NarrativeExpansion.CompanyScenes.proof(ctx,bro,"survival")!=null; },
    function RelicSubject(ctx, bro) { return ::NarrativeExpansion.CompanyScenes.proof(ctx,bro,"relic")!=null; },
    function PastSubject(ctx, bro) { return ::NarrativeExpansion.CompanyScenes.past(bro) && (bro.getDaysWithCompany()<=14 || ::NarrativeExpansion.CompanyScenes.proof(ctx,bro,"glory")!=null); },
    function PoorSubject(ctx, bro) { local p=::NarrativeExpansion.CompanyPay.comparison();return p!=null && p.Low.UID==::NarrativeExpansion.Scenes.uid(bro); },
    function RichSubject(ctx, bro) { local p=::NarrativeExpansion.CompanyPay.comparison();return p!=null && p.High.UID==::NarrativeExpansion.Scenes.uid(bro); },
    function PayWhen(ctx) { return ::NarrativeExpansion.CompanyPay.when(ctx); },
    function PayPrepare(ctx) { ::NarrativeExpansion.CompanyPay.prepare(ctx); },
    function PayPrompt(ctx, screen) { ::NarrativeExpansion.CompanyPay.prompt(ctx,screen); },
    function PayChoice(ctx, choice) { ::NarrativeExpansion.CompanyPay.choice(ctx,choice); },
    function CourtSurvivor(ctx, bro) { return bro.getSkills().hasSkill("trait.ne_unquiet_sleep"); },
    function CanBonus(ctx) { return ::NarrativeExpansion.CompanyPay.canBonus(ctx); },
    function CanRefusePay(ctx) { return ::NarrativeExpansion.CompanyPay.canRefuse(ctx); },
    function StoryChoice(ctx, choice) { ::NarrativeExpansion.Stories.choice(ctx,choice); },
    function LogLearner(ctx) {
        ctx.log("CUSTOM_ENTER actor=" + ctx.characters.name(ctx.actors.learner));
    },
    function MarkKeepsake(ctx, choice) {
        if (choice == "Keep") {
            ctx.state.item(ctx.actors.blade).set("NEStage2A.Keepsake", true);
            ctx.log("CUSTOM_CHOICE item_history=true");
        }
    }
};
