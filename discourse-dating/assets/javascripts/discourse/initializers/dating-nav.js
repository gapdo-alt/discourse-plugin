import { withPluginApi } from "discourse/lib/plugin-api";
import { i18n } from "discourse-i18n";

export default {
  name: "dating-nav",

  initialize(container) {
    const currentUser = container.lookup("service:current-user");
    if (!currentUser) {
      return;
    }

    withPluginApi((api) => {
      const siteSettings = api.container.lookup("service:site-settings");
      if (!siteSettings.dating_enabled || !siteSettings.dating_show_nav_link) {
        return;
      }

      api.addCommunitySectionLink({
        name: "dating",
        route: "dating",
        title: i18n("dating.nav_title"),
        text: i18n("dating.nav_title"),
        icon: "heart",
      });
    });
  },
};
