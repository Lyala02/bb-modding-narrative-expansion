(function () {
    "use strict";
    if (typeof TacticalScreen === "undefined") return;
    var proto = TacticalScreen.prototype;
    var destroy = proto.destroyDIV;
    function clear(owner) {
        if (owner.mNEEchoMarkers) owner.mNEEchoMarkers.remove();
        owner.mNEEchoMarkers = null;
    }
    proto.neUpdateEchoMarkers = function (rows) {
        if (!Array.isArray(rows) || rows.length > 256) return;
        if (!this.mContainer || !this.mContainer.length || rows.length === 0) { clear(this); return; }
        if (!this.mNEEchoMarkers) this.mNEEchoMarkers = jQuery('<div class="ne-echo-markers" aria-hidden="true"/>').appendTo(this.mContainer);
        var layer = this.mNEEchoMarkers, live = {};
        rows.forEach(function (row) {
            if (!row || !/^[0-9]+_[0-9]+$/.test(row.ID) ||
                typeof row.XRatio !== 'number' || !isFinite(row.XRatio) ||
                typeof row.YRatio !== 'number' || !isFinite(row.YRatio) ||
                !isFinite(row.Opacity) || row.Opacity < 0 || row.Opacity > 1 ||
                typeof row.Count !== "number" || row.Count < 1 || Math.floor(row.Count) !== row.Count) return;
            live[row.ID] = true;
            var marker = layer.children('[data-hex="' + row.ID + '"]');
            if (!marker.length) {
                marker = jQuery('<div class="ne-echo-marker"/>').attr('data-hex', row.ID).appendTo(layer);
                jQuery('<img/>').attr('src', 'coui://gfx/ui/skills/ne_remembered_cut.png').appendTo(marker);
            }
            // One transparent symbol marks the hex regardless of stacked
            // attacks. The active-effect tooltip retains the exact total.
            marker.css({left: (row.XRatio * 100) + '%', top: (row.YRatio * 100) + '%', opacity: row.Opacity});
        });
        layer.children().each(function () { if (!live[jQuery(this).attr('data-hex')]) jQuery(this).remove(); });
    };
    // The native parent hides its children. Keep the last markers while a
    // panel/turn transition hides it: the backend may not send unchanged rows.
    proto.destroyDIV = function () { clear(this); return destroy.apply(this, arguments); };
}());
