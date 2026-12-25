import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "dating-admin-nav",

  initialize(container) {
    const currentUser = container.lookup("service:current-user");
    if (!currentUser?.admin) {
      return;
    }

    withPluginApi((api) => {
      api.addAdminPluginConfigurationNav("discourse-dating", [
        {
          label: "admin.plugins.dating.title",
          route: "adminPlugins.show.dating",
        },
      ]);
    });
  },
};
