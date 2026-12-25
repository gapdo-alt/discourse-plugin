import { fn, get } from "@ember/helper";
import { on } from "@ember/modifier";
import RouteTemplate from "ember-route-template";
import { i18n } from "discourse-i18n";

function eq(a, b) {
  return a === b;
}

function genderLabel(value) {
  return i18n(`dating.genders.${value}`);
}

function targetGenderLabel(value) {
  return i18n(`dating.target_genders.${value}`);
}

function companyLabel(company) {
  if (company === "huawei") {
    return i18n("dating.companies.huawei");
  }
  return i18n("dating.companies.other");
}

function initialOf(value) {
  const text = String(value ?? "").trim();
  return text ? [...text][0].toUpperCase() : "?";
}

function signedAmount(amount) {
  return Number(amount) > 0 ? `+${amount}` : String(amount);
}

export default RouteTemplate(
  <template>
    <div class="dating-page">
      <div class="dating-wrap">
        <header class="dating-hero">
          <div class="dating-hero__copy">
            <p class="dating-eyebrow">{{i18n "dating.eyebrow"}}</p>
            <h1>{{i18n "dating.title"}}</h1>
            <p class="dating-subtitle">{{i18n "dating.subtitle"}}</p>
          </div>
          <div class="dating-wallet">
            <span>{{i18n "dating.points.balance"}}</span>
            <strong>{{@controller.balance}}</strong>
            <small>{{i18n "dating.points.balance_hint"}}</small>
          </div>
        </header>

        {{#if @controller.loading}}
          <div class="dating-card dating-empty">{{i18n "dating.loading"}}</div>
        {{else}}
          {{#if @controller.errorMessage}}
            <div class="dating-alert dating-alert--error" role="alert">
              <strong>{{i18n "dating.error_title"}}</strong>
              <span>{{@controller.errorMessage}}</span>
              <button
                type="button"
                class="dating-alert__close"
                aria-label={{i18n "dating.dismiss"}}
                {{on "click" @controller.dismissError}}
              >×</button>
            </div>
          {{/if}}

          {{#if @controller.flashMessage}}
            <div class="dating-alert dating-alert--success" role="status">
              <span>{{@controller.flashMessage}}</span>
              <button
                type="button"
                class="dating-alert__close"
                aria-label={{i18n "dating.dismiss"}}
                {{on "click" @controller.dismissFlash}}
              >×</button>
            </div>
          {{/if}}

          {{#if @controller.insufficient}}
            <section class="dating-card dating-points-help">
              <p class="dating-card__eyebrow">{{i18n "dating.insufficient.eyebrow"}}</p>
              <h2>{{i18n "dating.insufficient.title"}}</h2>
              <p>
                {{i18n
                  "dating.insufficient.body"
                  cost=@controller.insufficient.cost
                  balance=@controller.insufficient.balance
                }}
              </p>
              <ul class="dating-rule-list">
                <li>{{i18n "dating.earn.topic" count=@controller.rules.per_topic}}</li>
                <li>{{i18n "dating.earn.reply" count=@controller.rules.per_reply}}</li>
                <li>{{i18n "dating.earn.like_given" count=@controller.rules.per_like_given}}</li>
                <li>{{i18n "dating.earn.like_received" count=@controller.rules.per_like_received}}</li>
                <li>{{i18n "dating.earn.daily_cap" count=@controller.rules.daily_earn_cap}}</li>
              </ul>
              <div class="dating-actions">
                <a class="btn btn-primary" href="/new-topic">{{i18n "dating.insufficient.go_post"}}</a>
                <a class="btn btn-default" href="/">{{i18n "dating.insufficient.go_interact"}}</a>
                <button type="button" class="btn btn-flat" {{on "click" @controller.dismissInsufficient}}>
                  {{i18n "dating.close"}}
                </button>
              </div>
            </section>
          {{/if}}

          {{#if @controller.state}}
            {{#if @controller.editing}}
              <section class="dating-card">
                <p class="dating-card__eyebrow">{{i18n "dating.form.eyebrow"}}</p>
                <h2>
                  {{#if @controller.hasProfile}}
                    {{i18n "dating.form.edit_title"}}
                  {{else}}
                    {{i18n "dating.form.create_title"}}
                  {{/if}}
                </h2>
                <p class="dating-muted">{{i18n "dating.form.intro"}}</p>
                <p class="dating-note">{{i18n "dating.form.anonymous_hint"}}</p>

                <h3 class="dating-section-title">{{i18n "dating.form.section_basic"}}</h3>
                <div class="dating-form-grid">
                  <label class="dating-field">
                    <span>{{i18n "dating.fields.gender"}}</span>
                    <select
                      {{on "change" (fn @controller.updateField "gender")}}
                    >
                      <option value="" selected={{eq @controller.form.gender ""}}>
                        {{i18n "dating.form.choose"}}
                      </option>
                      {{#each @controller.genderOptions as |gender|}}
                        <option
                          value={{gender}}
                          selected={{eq @controller.form.gender gender}}
                        >{{genderLabel gender}}</option>
                      {{/each}}
                    </select>
                  </label>

                  <div class="dating-field dating-field--wide">
                    <span>{{i18n "dating.fields.birth_ym"}}</span>
                    <div class="dating-birth-row">
                      <select
                        aria-label={{i18n "dating.fields.birth_year"}}
                        {{on "change" (fn @controller.updateField "birth_year")}}
                      >
                        <option value="" selected={{eq @controller.form.birth_year ""}}>
                          {{i18n "dating.form.choose"}}
                        </option>
                        {{#each @controller.birthYears as |year|}}
                          <option
                            value={{year}}
                            selected={{eq @controller.form.birth_year year}}
                          >{{i18n "dating.fields.year_value" year=year}}</option>
                        {{/each}}
                      </select>
                      <select
                        aria-label={{i18n "dating.fields.birth_month"}}
                        {{on "change" (fn @controller.updateField "birth_month")}}
                      >
                        <option value="" selected={{eq @controller.form.birth_month ""}}>
                          {{i18n "dating.form.choose"}}
                        </option>
                        {{#each @controller.months as |month|}}
                          <option
                            value={{month}}
                            selected={{eq @controller.form.birth_month month}}
                          >{{i18n "dating.fields.month_value" month=month}}</option>
                        {{/each}}
                      </select>
                      <label class="dating-inline-check">
                        <input
                          type="checkbox"
                          checked={{@controller.form.birth_private}}
                          {{on "change" (fn @controller.updateField "birth_private")}}
                        />
                        <span>{{i18n "dating.fields.birth_private"}}</span>
                      </label>
                    </div>
                  </div>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.height_cm"}}</span>
                    <input
                      type="number"
                      min="100"
                      max="250"
                      value={{@controller.form.height_cm}}
                      placeholder="170"
                      {{on "input" (fn @controller.updateField "height_cm")}}
                    />
                  </label>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.weight_kg"}}</span>
                    <input
                      type="number"
                      min="25"
                      max="300"
                      value={{@controller.form.weight_kg}}
                      placeholder="60"
                      {{on "input" (fn @controller.updateField "weight_kg")}}
                    />
                  </label>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.annual_income_wan"}}</span>
                    <input
                      type="number"
                      min="0"
                      max="100000"
                      value={{@controller.form.annual_income_wan}}
                      placeholder="20"
                      {{on "input" (fn @controller.updateField "annual_income_wan")}}
                    />
                  </label>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.company"}}</span>
                    <select
                      {{on "change" (fn @controller.updateField "company")}}
                    >
                      {{#each @controller.companyOptions as |company|}}
                        <option
                          value={{company}}
                          selected={{eq @controller.form.company company}}
                        >{{companyLabel company}}</option>
                      {{/each}}
                    </select>
                  </label>

                </div>

                {{#if (eq @controller.form.company "huawei")}}
                  {{#if @controller.state.huawei_eligible}}
                    <p class="dating-note dating-note--ok">
                      {{i18n "dating.form.huawei_ok"}}
                    </p>
                  {{else}}
                    <p class="dating-note dating-note--warn">
                      {{i18n "dating.form.huawei_required"}}
                      <a href="/snowball">{{i18n "dating.form.go_verify"}}</a>
                    </p>
                  {{/if}}
                {{/if}}

                <label class="dating-field dating-field--full">
                  <span>{{i18n "dating.fields.bio"}}</span>
                  <textarea
                    rows="4"
                    maxlength="500"
                    placeholder={{i18n "dating.fields.bio_placeholder"}}
                    {{on "input" (fn @controller.updateField "bio")}}
                  >{{@controller.form.bio}}</textarea>
                </label>

                <h3 class="dating-section-title">{{i18n "dating.form.section_target"}}</h3>
                <p class="dating-muted">{{i18n "dating.form.target_hint"}}</p>
                <div class="dating-form-grid">
                  <label class="dating-field">
                    <span>{{i18n "dating.fields.target_gender"}}</span>
                    <select
                      {{on "change" (fn @controller.updateField "target_gender")}}
                    >
                      {{#each @controller.targetGenderOptions as |gender|}}
                        <option
                          value={{gender}}
                          selected={{eq @controller.form.target_gender gender}}
                        >{{targetGenderLabel gender}}</option>
                      {{/each}}
                    </select>
                  </label>

                  <div class="dating-field dating-field--range">
                    <span>{{i18n "dating.fields.target_age_range"}}</span>
                    <div class="dating-range-row">
                      <input
                        type="number"
                        min="18"
                        max="120"
                        aria-label={{i18n "dating.fields.target_age_min"}}
                        placeholder={{i18n "dating.fields.min_value"}}
                        value={{@controller.form.target_age_min}}
                        {{on "input" (fn @controller.updateField "target_age_min")}}
                      />
                      <span class="dating-range-separator">—</span>
                      <input
                        type="number"
                        min="18"
                        max="120"
                        aria-label={{i18n "dating.fields.target_age_max"}}
                        placeholder={{i18n "dating.fields.max_value"}}
                        value={{@controller.form.target_age_max}}
                        {{on "input" (fn @controller.updateField "target_age_max")}}
                      />
                    </div>
                  </div>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.target_height_min"}}</span>
                    <input
                      type="number"
                      min="0"
                      max="250"
                      value={{@controller.form.target_height_min}}
                      {{on "input" (fn @controller.updateField "target_height_min")}}
                    />
                  </label>

                  <label class="dating-field">
                    <span>{{i18n "dating.fields.target_income_min_wan"}}</span>
                    <input
                      type="number"
                      min="0"
                      max="100000"
                      value={{@controller.form.target_income_min_wan}}
                      {{on "input" (fn @controller.updateField "target_income_min_wan")}}
                    />
                  </label>
                </div>

                <label class="dating-field dating-field--full dating-field--inline">
                  <input
                    type="checkbox"
                    checked={{@controller.form.active}}
                    {{on "change" (fn @controller.updateField "active")}}
                  />
                  <span>{{i18n "dating.fields.active"}}</span>
                </label>
                <p class="dating-muted dating-muted--small">{{i18n "dating.fields.active_hint"}}</p>

                <h3 class="dating-section-title">{{i18n "dating.form.section_mbti"}}</h3>
                <p class="dating-muted">{{i18n "dating.form.mbti_hint"}}</p>
                {{#if @controller.state.profile.mbti}}
                  <p class="dating-note dating-note--ok">
                    {{i18n "dating.form.mbti_current" type=@controller.state.profile.mbti}}
                  </p>
                {{/if}}
                <div class="dating-mbti-list">
                  {{#each @controller.mbtiQuestions as |q|}}
                    <fieldset class="dating-mbti-question">
                      <legend>{{i18n "dating.mbti.number" number=q.number}} {{q.text}}</legend>
                      <label>
                        <input
                          type="radio"
                          name={{q.id}}
                          checked={{eq (get @controller.form.mbti_answers q.id) "a"}}
                          {{on "change" (fn @controller.setAnswer q.id "a")}}
                        />
                        <span>{{q.a}}</span>
                      </label>
                      <label>
                        <input
                          type="radio"
                          name={{q.id}}
                          checked={{eq (get @controller.form.mbti_answers q.id) "b"}}
                          {{on "change" (fn @controller.setAnswer q.id "b")}}
                        />
                        <span>{{q.b}}</span>
                      </label>
                    </fieldset>
                  {{/each}}
                </div>

                <div class="dating-actions dating-actions--save">
                  <button
                    type="button"
                    class="btn btn-primary"
                    disabled={{@controller.saving}}
                    {{on "click" @controller.saveProfile}}
                  >
                    {{#if @controller.saving}}
                      {{i18n "dating.saving"}}
                    {{else}}
                      {{i18n "dating.save"}}
                    {{/if}}
                  </button>
                  {{#if @controller.hasProfile}}
                    <button
                      type="button"
                      class="btn btn-flat"
                      disabled={{@controller.saving}}
                      {{on "click" @controller.cancelEdit}}
                    >{{i18n "dating.cancel"}}</button>
                  {{/if}}
                </div>
              </section>
            {{else}}
              <section class="dating-card dating-profile-card">
                <div class="dating-profile-card__top">
                  <div class="dating-avatar">{{initialOf @controller.state.profile.alias}}</div>
                  <div>
                    <p class="dating-card__eyebrow">{{i18n "dating.profile.eyebrow"}}</p>
                    <h2>{{@controller.state.profile.alias}}</h2>
                    <p class="dating-muted">{{i18n "dating.profile.anonymous_hint"}}</p>
                  </div>
                  <button
                    type="button"
                    class="btn btn-default"
                    {{on "click" @controller.editProfile}}
                  >{{i18n "dating.profile.edit"}}</button>
                </div>
                <div class="dating-summary-grid">
                  <div>
                    <span>{{i18n "dating.fields.gender"}}</span>
                    <strong>{{genderLabel @controller.state.profile.gender}}</strong>
                  </div>
                  <div>
                    <span>{{i18n "dating.profile.age"}}</span>
                    <strong>{{i18n "dating.age_years" age=@controller.state.profile.age}}</strong>
                  </div>
                  <div>
                    <span>{{i18n "dating.profile.mbti"}}</span>
                    <strong>{{@controller.state.profile.mbti}}</strong>
                  </div>
                  <div>
                    <span>{{i18n "dating.profile.status"}}</span>
                    <strong>
                      {{#if @controller.state.profile.active}}
                        {{i18n "dating.profile.matching_on"}}
                      {{else}}
                        {{i18n "dating.profile.matching_paused"}}
                      {{/if}}
                    </strong>
                  </div>
                </div>
              </section>
            {{/if}}

            <section class="dating-card">
              <div class="dating-card__head">
                <div>
                  <h2>{{i18n "dating.photos.title"}}</h2>
                  <p class="dating-muted">{{i18n "dating.photos.hint" count=@controller.maxPhotos}}</p>
                </div>
              </div>
              <div class="dating-photo-grid">
                {{#each @controller.photos as |photo|}}
                  <div class="dating-photo-item">
                    <img src={{photo.url}} alt={{i18n "dating.photos.alt"}} />
                    <button
                      type="button"
                      class="btn btn-default dating-photo-remove"
                      {{on "click" (fn @controller.removePhoto photo)}}
                    >{{i18n "dating.photos.remove"}}</button>
                  </div>
                {{else}}
                  <p class="dating-empty dating-empty--small">{{i18n "dating.photos.empty"}}</p>
                {{/each}}
              </div>
              <label class="dating-upload-label">
                <span>{{#if @controller.uploading}}{{i18n "dating.photos.uploading"}}{{else}}{{i18n "dating.photos.upload"}}{{/if}}</span>
                <input
                  type="file"
                  accept="image/jpeg,image/png,image/webp,image/gif"
                  multiple
                  disabled={{@controller.uploading}}
                  {{on "change" @controller.uploadPhotos}}
                />
              </label>
              <p class="dating-muted dating-muted--small">{{i18n "dating.photos.private_hint"}}</p>
            </section>

            {{#unless @controller.editing}}
              <section class="dating-card">
                <div class="dating-card__head">
                  <div>
                    <h2>{{i18n "dating.matches.title"}}</h2>
                    <p class="dating-muted">{{i18n "dating.matches.hint" relay_bot=@controller.state.relay_bot_name}}</p>
                  </div>
                </div>

                {{#if @controller.matches.length}}
                  <div class="dating-matches">
                    {{#each @controller.matches as |match|}}
                      <article class="dating-match">
                        <div class="dating-match__head">
                          <div class="dating-avatar dating-avatar--small">{{initialOf match.alias}}</div>
                          <div class="dating-match__identity">
                            <h3>{{match.alias}}</h3>
                            <p class="dating-match__meta">
                              {{genderLabel match.basic.gender}}
                              ·
                              {{i18n "dating.age_years" age=match.basic.age}}
                              · MBTI {{match.basic.mbti}}
                            </p>
                            {{#if match.basic.huawei_verified}}
                              <span class="dating-badge">{{i18n "dating.matches.huawei_badge"}}</span>
                            {{/if}}
                          </div>
                        </div>

                        {{#if match.unlocked}}
                          <div class="dating-details">
                            {{#unless match.details.birth_private}}
                              <div class="dating-detail">
                                <span>{{i18n "dating.details.birth"}}</span>
                                <strong>
                                  {{i18n
                                    "dating.details.birth_value"
                                    year=match.details.birth_year
                                    month=match.details.birth_month
                                  }}
                                </strong>
                              </div>
                            {{/unless}}
                            <div class="dating-detail">
                              <span>{{i18n "dating.fields.height_cm"}}</span>
                              <strong>{{i18n "dating.details.height_value" value=match.details.height_cm}}</strong>
                            </div>
                            <div class="dating-detail">
                              <span>{{i18n "dating.fields.weight_kg"}}</span>
                              <strong>{{i18n "dating.details.weight_value" value=match.details.weight_kg}}</strong>
                            </div>
                            <div class="dating-detail">
                              <span>{{i18n "dating.fields.annual_income_wan"}}</span>
                              <strong>{{i18n "dating.details.income_value" value=match.details.annual_income_wan}}</strong>
                            </div>
                            <div class="dating-detail">
                              <span>{{i18n "dating.fields.company"}}</span>
                              <strong>{{companyLabel match.details.company}}</strong>
                            </div>
                          </div>
                          <div class="dating-bio">
                            <span>{{i18n "dating.fields.bio"}}</span>
                            <p>{{#if match.details.bio}}{{match.details.bio}}{{else}}{{i18n "dating.details.bio_empty"}}{{/if}}</p>
                          </div>
                          {{#if match.details.photos.length}}
                            <div class="dating-detail-photos">
                              {{#each match.details.photos as |photo|}}
                                <a href={{photo.url}} target="_blank" rel="noopener">
                                  <img src={{photo.url}} alt={{i18n "dating.photos.alt"}} loading="lazy" />
                                </a>
                              {{/each}}
                            </div>
                          {{/if}}
                        {{else}}
                          <div class="dating-locked">
                            <span class="dating-locked__icon">🔒</span>
                            <p>{{i18n "dating.matches.locked_hint" cost=@controller.rules.unlock_cost}}</p>
                          </div>
                        {{/if}}

                        <div class="dating-actions">
                          {{#unless match.unlocked}}
                            <button
                              type="button"
                              class="btn btn-primary"
                              disabled={{eq @controller.busyMatchId match.public_id}}
                              {{on "click" (fn @controller.unlockMatch match)}}
                            >
                              {{i18n "dating.matches.unlock" cost=@controller.rules.unlock_cost}}
                            </button>
                          {{/unless}}
                          <button
                            type="button"
                            class="btn btn-primary"
                            disabled={{eq @controller.busyMatchId match.public_id}}
                            {{on "click" (fn @controller.openRelay match)}}
                          >{{i18n "dating.matches.relay"}}</button>
                          <button
                            type="button"
                            class="btn btn-default"
                            disabled={{eq @controller.busyMatchId match.public_id}}
                            {{on "click" (fn @controller.blockMatch match)}}
                          >{{i18n "dating.matches.block"}}</button>
                          <button
                            type="button"
                            class="btn btn-default"
                            disabled={{eq @controller.busyMatchId match.public_id}}
                            {{on "click" (fn @controller.openReport match)}}
                          >{{i18n "dating.matches.report"}}</button>
                        </div>

                        {{#if (eq @controller.reportingMatchId match.public_id)}}
                          <div class="dating-report-box">
                            <h4>{{i18n "dating.report.title" alias=match.alias}}</h4>
                            <label class="dating-field">
                              <span>{{i18n "dating.report.reason"}}</span>
                              <select {{on "change" @controller.updateReportReason}}>
                                <option value="harassment" selected={{eq @controller.reportReason "harassment"}}>
                                  {{i18n "dating.report.reasons.harassment"}}
                                </option>
                                <option value="fake_profile" selected={{eq @controller.reportReason "fake_profile"}}>
                                  {{i18n "dating.report.reasons.fake_profile"}}
                                </option>
                                <option value="inappropriate" selected={{eq @controller.reportReason "inappropriate"}}>
                                  {{i18n "dating.report.reasons.inappropriate"}}
                                </option>
                                <option value="spam" selected={{eq @controller.reportReason "spam"}}>
                                  {{i18n "dating.report.reasons.spam"}}
                                </option>
                                <option value="other" selected={{eq @controller.reportReason "other"}}>
                                  {{i18n "dating.report.reasons.other"}}
                                </option>
                              </select>
                            </label>
                            <label class="dating-field dating-field--full">
                              <span>{{i18n "dating.report.details"}}</span>
                              <textarea
                                rows="3"
                                maxlength="1000"
                                placeholder={{i18n "dating.report.details_placeholder"}}
                                {{on "input" @controller.updateReportDetails}}
                              >{{@controller.reportDetails}}</textarea>
                            </label>
                            <div class="dating-actions">
                              <button
                                type="button"
                                class="btn btn-primary"
                                disabled={{@controller.reportBusy}}
                                {{on "click" @controller.submitReport}}
                              >
                                {{#if @controller.reportBusy}}
                                  {{i18n "dating.report.submitting"}}
                                {{else}}
                                  {{i18n "dating.report.submit"}}
                                {{/if}}
                              </button>
                              <button
                                type="button"
                                class="btn btn-flat"
                                disabled={{@controller.reportBusy}}
                                {{on "click" @controller.cancelReport}}
                              >{{i18n "dating.cancel"}}</button>
                            </div>
                          </div>
                        {{/if}}
                      </article>
                    {{/each}}
                  </div>
                {{else}}
                  <div class="dating-empty">
                    <p>{{i18n "dating.matches.empty"}}</p>
                  </div>
                {{/if}}
              </section>
            {{/unless}}

            {{#if @controller.state.blocked.length}}
              <section class="dating-card">
                <h2>{{i18n "dating.blocks.title"}}</h2>
                <p class="dating-muted">{{i18n "dating.blocks.hint"}}</p>
                <div class="dating-blocked-list">
                  {{#each @controller.state.blocked as |entry|}}
                    <div class="dating-blocked-row">
                      <span>{{entry.alias}}</span>
                      <button
                        type="button"
                        class="btn btn-default"
                        {{on "click" (fn @controller.unblockUser entry)}}
                      >{{i18n "dating.blocks.unblock"}}</button>
                    </div>
                  {{/each}}
                </div>
              </section>
            {{/if}}

            {{#if @controller.state.recent_point_entries.length}}
              <section class="dating-card">
                <h2>{{i18n "dating.points.ledger_title"}}</h2>
                <ul class="dating-ledger">
                  {{#each @controller.state.recent_point_entries as |entry|}}
                    <li>
                      <span>{{entry.note}}</span>
                      <strong>{{signedAmount entry.amount}}</strong>
                    </li>
                  {{/each}}
                </ul>
              </section>
            {{/if}}
          {{else}}
            <div class="dating-card dating-empty">
              <p>{{i18n "dating.load_failed"}}</p>
              <button
                type="button"
                class="btn btn-primary"
                {{on "click" @controller.reloadState}}
              >{{i18n "dating.retry"}}</button>
            </div>
          {{/if}}
        {{/if}}
      </div>
    </div>
  </template>
);
