import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import RouteTemplate from "ember-route-template";
import { i18n } from "discourse-i18n";

function eq(a, b) {
  return a === b;
}

function reasonLabel(reason) {
  return i18n(`admin.plugins.dating.reasons.${reason}`);
}

function shortTime(value) {
  return String(value ?? "").slice(0, 19).replace("T", " ");
}

export default RouteTemplate(
  <template>
    <div class="dating-admin admin-detail">
      <h2>{{i18n "admin.plugins.dating.title"}}</h2>
      <p class="dating-muted">{{i18n "admin.plugins.dating.description"}}</p>

      <div class="dating-admin__counts">
        <span>{{i18n "admin.plugins.dating.open_count" count=@controller.counts.open}}</span>
        <span>{{i18n "admin.plugins.dating.resolved_count" count=@controller.counts.resolved}}</span>
      </div>

      {{#if @controller.errorMessage}}
        <div class="dating-alert dating-alert--error">{{@controller.errorMessage}}</div>
      {{/if}}

      {{#if @controller.reports.length}}
        <div class="dating-admin__reports">
          {{#each @controller.reports as |report|}}
            <article class="dating-admin__report {{if (eq report.status 'resolved') 'dating-admin__report--resolved'}}">
              <header>
                <strong>{{report.reporter_username}}</strong>
                <span>→</span>
                <strong>{{report.reported_username}}</strong>
                <span class="dating-admin__status">
                  {{#if (eq report.status "open")}}
                    {{i18n "admin.plugins.dating.status_open"}}
                  {{else}}
                    {{i18n "admin.plugins.dating.status_resolved"}}
                  {{/if}}
                </span>
              </header>
              <p class="dating-admin__reason">{{reasonLabel report.reason}}</p>
              {{#if report.details}}
                <p class="dating-admin__details">{{report.details}}</p>
              {{/if}}
              <footer>
                <time>{{shortTime report.created_at}}</time>
                <button
                  type="button"
                  class="btn btn-default"
                  disabled={{eq @controller.busyReportId report.id}}
                  {{on "click" (fn @controller.toggleReport report)}}
                >
                  {{#if (eq report.status "open")}}
                    {{i18n "admin.plugins.dating.mark_resolved"}}
                  {{else}}
                    {{i18n "admin.plugins.dating.mark_open"}}
                  {{/if}}
                </button>
              </footer>
            </article>
          {{/each}}
        </div>
      {{else}}
        <div class="dating-empty">{{i18n "admin.plugins.dating.no_reports"}}</div>
      {{/if}}
    </div>
  </template>
);
