import Controller from "@ember/controller";
import { action } from "@ember/object";
import { tracked } from "@glimmer/tracking";
import { ajax } from "discourse/lib/ajax";
import { i18n } from "discourse-i18n";

export default class AdminPluginsShowDatingController extends Controller {
  @tracked reports = [];
  @tracked counts = { open: 0, resolved: 0 };
  @tracked busyReportId = null;
  @tracked errorMessage = "";

  @action
  async toggleReport(report) {
    this.errorMessage = "";
    this.busyReportId = report.id;
    const nextStatus = report.status === "open" ? "resolved" : "open";
    try {
      const data = await ajax(`/admin/dating/reports/${report.id}`, {
        type: "PUT",
        data: { status: nextStatus },
      });
      this.reports = this.reports.map((item) =>
        item.id === data.report.id ? data.report : item,
      );
      this.counts = {
        open: this.reports.filter((item) => item.status === "open").length,
        resolved: this.reports.filter((item) => item.status === "resolved").length,
      };
    } catch {
      this.errorMessage = i18n("admin.plugins.dating.update_failed");
    } finally {
      this.busyReportId = null;
    }
  }
}
