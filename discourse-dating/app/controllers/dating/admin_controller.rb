# frozen_string_literal: true

module ::Dating
  class AdminController < ::Admin::AdminController
    requires_plugin ::Dating::PLUGIN_NAME

    def reports
      reports =
        DatingReport.includes(:reporter, :reported).order(created_at: :desc).limit(500).to_a
      render json: {
               reports: reports.map { |report| report_json(report) },
               counts: {
                 open: reports.count { |report| report.status == "open" },
                 resolved: reports.count { |report| report.status == "resolved" },
               },
             }
    end

    def update_report
      report = DatingReport.find(params[:id])
      status = params[:status].to_s
      unless DatingReport::STATUSES.include?(status)
        return render_json_error(I18n.t("dating.errors.invalid_report_status"), status: 422)
      end

      report.status = status
      report.resolved_at = status == "resolved" ? Time.zone.now : nil
      report.handled_by_id = current_user.id
      report.save!
      render json: { report: report_json(report.reload) }
    rescue ActiveRecord::RecordInvalid => e
      render_json_error(e.record.errors.map(&:message).uniq.join("；"), status: 422)
    end

    private

    def report_json(report)
      {
        id: report.id,
        reason: report.reason,
        details: report.details,
        status: report.status,
        created_at: report.created_at.iso8601,
        resolved_at: report.resolved_at&.iso8601,
        reporter_username: report.reporter&.username,
        reported_username: report.reported&.username,
      }
    end
  end
end
