sap.ui.define([
    "sap/ui/core/mvc/ControllerExtension"
], function (ControllerExtension) {
    "use strict";

    function toISODate(date) {
        return date.toISOString().slice(0, 10);
    }

    return ControllerExtension.extend("orderui.ext.controller.ListReportExt", {
        override: {
            onInit: function () {
                var extensionAPI = this.base.getExtensionAPI();

                var today = new Date();
                var thirtyDaysAgo = new Date();
                thirtyDaysAgo.setDate(today.getDate() - 30);

                // Default the List Report to show orders placed in the last 30 days.
                extensionAPI.setFilterValues("orderDate", "BT", [toISODate(thirtyDaysAgo), toISODate(today)]);
            }
        }
    });
});
