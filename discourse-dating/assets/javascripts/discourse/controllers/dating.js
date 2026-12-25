import Controller from "@ember/controller";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { tracked } from "@glimmer/tracking";
import { ajax } from "discourse/lib/ajax";
import { i18n } from "discourse-i18n";
import {
  GENDER_OPTIONS,
  TARGET_GENDER_OPTIONS,
  COMPANY_OPTIONS,
  REPORT_REASONS,
  MBTI_QUESTIONS,
} from "discourse/plugins/discourse-dating/discourse/lib/dating-constants";

const PROFILE_NUMBERS = [
  "birth_year",
  "birth_month",
  "height_cm",
  "weight_kg",
  "annual_income_wan",
  "target_age_min",
  "target_age_max",
  "target_height_min",
  "target_income_min_wan",
];

function blankForm() {
  return {
    gender: "",
    birth_year: "",
    birth_month: "",
    birth_private: false,
    height_cm: "",
    weight_kg: "",
    annual_income_wan: "",
    company: "other",
    company_name: "",
    bio: "",
    target_gender: "any",
    target_age_min: "18",
    target_age_max: "45",
    target_height_min: "150",
    target_income_min_wan: "0",
    active: true,
    mbti_answers: {},
  };
}

export default class DatingController extends Controller {
  @service currentUser;

  @tracked state = null;
  @tracked form = blankForm();
  @tracked editing = true;
  @tracked loading = true;
  @tracked saving = false;
  @tracked uploading = false;
  @tracked busyMatchId = null;
  @tracked errorMessage = "";
  @tracked flashMessage = "";
  @tracked insufficient = null;
  @tracked reportingMatchId = null;
  @tracked reportReason = "fake_profile";
  @tracked reportDetails = "";
  @tracked reportBusy = false;

  constructor() {
    super(...arguments);
    this._loadState(true);
  }

  get balance() {
    return this.state?.wallet_balance ?? 0;
  }

  get rules() {
    return this.state?.points_rules ?? {};
  }

  get photos() {
    return this.state?.photos ?? [];
  }

  get matches() {
    return this.state?.matches ?? [];
  }

  get maxPhotos() {
    return this.state?.max_photos ?? 3;
  }

  get hasProfile() {
    return Boolean(this.state?.profile);
  }

  get genderOptions() {
    return GENDER_OPTIONS;
  }

  get targetGenderOptions() {
    return TARGET_GENDER_OPTIONS;
  }

  get companyOptions() {
    return COMPANY_OPTIONS;
  }

  get birthYears() {
    const latest = new Date().getFullYear() - 18;
    const years = [];
    for (let year = latest; year >= latest - 82; year--) {
      years.push(String(year));
    }
    if (this.form.birth_year && !years.includes(String(this.form.birth_year))) {
      years.unshift(String(this.form.birth_year));
    }
    return years;
  }

  get months() {
    return Array.from({ length: 12 }, (_, index) => String(index + 1));
  }

  get mbtiQuestions() {
    return MBTI_QUESTIONS.map(({ id }, index) => ({
      id,
      number: index + 1,
      text: i18n(`dating.mbti.${id}.text`),
      a: i18n(`dating.mbti.${id}.a`),
      b: i18n(`dating.mbti.${id}.b`),
    }));
  }

  get reportReasonOptions() {
    return REPORT_REASONS.map((value) => ({
      value,
      label: i18n(`dating.report.reasons.${value}`),
    }));
  }

  get reportTargetAlias() {
    const match = this.matches.find((item) => item.public_id === this.reportingMatchId);
    return match?.alias ?? "";
  }

  async _loadState(resetForm = false) {
    this.loading = true;
    this.errorMessage = "";
    try {
      const data = await ajax("/dating/state");
      this.state = data;
      if (resetForm) {
        if (data.profile) {
          this.form = this._formFromProfile(data.profile);
          this.editing = false;
        } else {
          this.form = blankForm();
          this.editing = true;
        }
      }
    } catch (error) {
      this.errorMessage = this._extractError(error);
    } finally {
      this.loading = false;
    }
  }

  _formFromProfile(profile) {
    const form = blankForm();
    form.gender = profile.gender ?? "";
    form.birth_year = profile.birth_year ? String(profile.birth_year) : "";
    form.birth_month = profile.birth_month ? String(profile.birth_month) : "";
    form.birth_private = Boolean(profile.birth_private);
    form.height_cm = profile.height_cm ? String(profile.height_cm) : "";
    form.weight_kg = profile.weight_kg ? String(profile.weight_kg) : "";
    form.annual_income_wan =
      profile.annual_income_wan !== null && profile.annual_income_wan !== undefined
        ? String(profile.annual_income_wan)
        : "";
    form.company = profile.company ?? "other";
    form.company_name = profile.company_name ?? "";
    form.bio = profile.bio ?? "";
    form.target_gender = profile.target_gender ?? "any";
    form.target_age_min = String(profile.target_age_min ?? 18);
    form.target_age_max = String(profile.target_age_max ?? 45);
    form.target_height_min = String(profile.target_height_min ?? 150);
    form.target_income_min_wan = String(profile.target_income_min_wan ?? 0);
    form.active = profile.active !== false;
    form.mbti_answers = {};
    for (const { id } of MBTI_QUESTIONS) {
      if (profile.mbti_answers?.[id]) {
        form.mbti_answers[id] = profile.mbti_answers[id];
      }
    }
    return form;
  }

  _payload() {
    const payload = { ...this.form };
    for (const key of PROFILE_NUMBERS) {
      payload[key] =
        payload[key] === "" || payload[key] === null || payload[key] === undefined
          ? null
          : Number(payload[key]);
    }
    payload.birth_private = Boolean(payload.birth_private);
    payload.active = Boolean(payload.active);
    payload.mbti_answers = { ...(payload.mbti_answers || {}) };
    return payload;
  }

  _extractError(error) {
    const json = error?.jqXHR?.responseJSON;
    if (json) {
      if (Array.isArray(json.errors) && json.errors.length) {
        return json.errors.join("；");
      }
      if (json.error) {
        return json.error;
      }
      if (json.message) {
        return json.message;
      }
    }
    return i18n("dating.errors.generic");
  }

  _clearMessages() {
    this.errorMessage = "";
    this.flashMessage = "";
  }

  @action
  async reloadState() {
    await this._loadState(true);
  }

  @action
  updateField(key, event) {
    const target = event.target;
    const value = target.type === "checkbox" ? target.checked : target.value;
    this.form = { ...this.form, [key]: value };
  }

  @action
  setAnswer(questionId, choice) {
    this.form = {
      ...this.form,
      mbti_answers: { ...this.form.mbti_answers, [questionId]: choice },
    };
  }

  @action
  editProfile() {
    this._clearMessages();
    if (this.state?.profile) {
      this.form = this._formFromProfile(this.state.profile);
    }
    this.editing = true;
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  @action
  cancelEdit() {
    if (!this.state?.profile) {
      return;
    }
    this.form = this._formFromProfile(this.state.profile);
    this.editing = false;
    this._clearMessages();
  }

  @action
  async saveProfile() {
    this._clearMessages();
    this.saving = true;
    try {
      const data = await ajax("/dating/profile", {
        type: "PUT",
        data: this._payload(),
      });
      this.state = data;
      this.form = this._formFromProfile(data.profile);
      this.editing = false;
      this.flashMessage = i18n("dating.saved");
      window.scrollTo({ top: 0, behavior: "smooth" });
    } catch (error) {
      this.errorMessage = this._extractError(error);
    } finally {
      this.saving = false;
    }
  }

  @action
  async uploadPhotos(event) {
    const input = event.target;
    const files = Array.from(input.files || []);
    if (!files.length) {
      return;
    }

    this._clearMessages();
    if (this.photos.length + files.length > this.maxPhotos) {
      this.errorMessage = i18n("dating.errors.too_many_photos", {
        count: this.maxPhotos,
      });
      input.value = "";
      return;
    }

    this.uploading = true;
    try {
      for (const file of files) {
        const formData = new FormData();
        formData.append("file", file);
        this.state = await ajax("/dating/photos", {
          type: "POST",
          data: formData,
          processData: false,
          contentType: false,
        });
      }
      this.flashMessage = i18n("dating.photos.uploaded");
    } catch (error) {
      this.errorMessage = this._extractError(error);
    } finally {
      this.uploading = false;
      input.value = "";
    }
  }

  @action
  async removePhoto(photo) {
    if (!window.confirm(i18n("dating.photos.remove_confirm"))) {
      return;
    }
    this._clearMessages();
    try {
      this.state = await ajax(`/dating/photos/${photo.id}`, { type: "DELETE" });
      this.flashMessage = i18n("dating.photos.removed");
    } catch (error) {
      this.errorMessage = this._extractError(error);
    }
  }

  @action
  async unlockMatch(match) {
    const cost = this.rules.unlock_cost ?? 0;
    if (
      !window.confirm(
        i18n("dating.matches.unlock_confirm", {
          alias: match.alias,
          cost,
        }),
      )
    ) {
      return;
    }

    this._clearMessages();
    this.busyMatchId = match.public_id;
    try {
      const data = await ajax(`/dating/matches/${match.public_id}/unlock`, {
        type: "POST",
      });
      this.state = data;
      this.flashMessage = i18n("dating.matches.unlocked");
    } catch (error) {
      const json = error?.jqXHR?.responseJSON;
      if (json?.error_type === "insufficient_points") {
        this.insufficient = json;
      } else {
        this.errorMessage = this._extractError(error);
      }
    } finally {
      this.busyMatchId = null;
    }
  }

  @action
  dismissInsufficient() {
    this.insufficient = null;
  }

  @action
  async openRelay(match) {
    this._clearMessages();
    this.busyMatchId = match.public_id;
    try {
      const data = await ajax(`/dating/matches/${match.public_id}/relay`, {
        type: "POST",
      });
      if (data?.topic_url) {
        window.location.href = data.topic_url;
      }
    } catch (error) {
      this.errorMessage = this._extractError(error);
      this.busyMatchId = null;
    }
  }

  @action
  async blockMatch(match) {
    if (!window.confirm(i18n("dating.matches.block_confirm", { alias: match.alias }))) {
      return;
    }
    this._clearMessages();
    this.busyMatchId = match.public_id;
    try {
      this.state = await ajax(`/dating/matches/${match.public_id}/block`, {
        type: "POST",
      });
      this.flashMessage = i18n("dating.matches.blocked");
      if (this.reportingMatchId === match.public_id) {
        this.reportingMatchId = null;
      }
    } catch (error) {
      this.errorMessage = this._extractError(error);
    } finally {
      this.busyMatchId = null;
    }
  }

  @action
  async unblockUser(entry) {
    if (!window.confirm(i18n("dating.blocks.unblock_confirm", { alias: entry.alias }))) {
      return;
    }
    this._clearMessages();
    try {
      this.state = await ajax(`/dating/blocks/${entry.public_id}`, {
        type: "DELETE",
      });
      this.flashMessage = i18n("dating.matches.unblocked");
    } catch (error) {
      this.errorMessage = this._extractError(error);
    }
  }

  @action
  openReport(match) {
    this._clearMessages();
    this.reportingMatchId = match.public_id;
    this.reportReason = "fake_profile";
    this.reportDetails = "";
  }

  @action
  cancelReport() {
    this.reportingMatchId = null;
    this.reportDetails = "";
    this.reportReason = "fake_profile";
  }

  @action
  updateReportReason(event) {
    this.reportReason = event.target.value;
  }

  @action
  updateReportDetails(event) {
    this.reportDetails = event.target.value;
  }

  @action
  async submitReport() {
    if (!this.reportingMatchId) {
      return;
    }
    this.reportBusy = true;
    this._clearMessages();
    try {
      const data = await ajax(`/dating/matches/${this.reportingMatchId}/report`, {
        type: "POST",
        data: { reason: this.reportReason, details: this.reportDetails },
      });
      this.state = data;
      this.flashMessage = i18n("dating.matches.reported");
      this.reportingMatchId = null;
      this.reportDetails = "";
    } catch (error) {
      this.errorMessage = this._extractError(error);
    } finally {
      this.reportBusy = false;
    }
  }

  @action
  dismissFlash() {
    this.flashMessage = "";
  }

  @action
  dismissError() {
    this.errorMessage = "";
  }
}
