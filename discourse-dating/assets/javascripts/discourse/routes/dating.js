import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";

export default class DatingRoute extends DiscourseRoute {
  titleToken() {
    return i18n("dating.title");
  }

  beforeModel() {
    if (!this.currentUser) {
      this.session.requireAuthentication(this);
    }
  }
}
