import { service } from "@ember/service";
import DiscourseRoute from "discourse/routes/discourse";
import { ajax } from "discourse/lib/ajax";

export default class AdminPluginsShowDatingRoute extends DiscourseRoute {
  @service currentUser;

  async model() {
    if (!this.currentUser?.admin) {
      return { reports: [], counts: { open: 0, resolved: 0 } };
    }
    return await ajax("/admin/dating/reports");
  }

  setupController(controller, model) {
    super.setupController(controller, model);
    controller.reports = model?.reports ?? [];
    controller.counts = model?.counts ?? { open: 0, resolved: 0 };
  }
}
