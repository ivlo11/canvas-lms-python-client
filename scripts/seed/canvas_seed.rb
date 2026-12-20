# frozen_string_literal: true

#
# Copyright (C) 2018 - present Instructure, Inc.
#
# This file is part of Canvas.
#
# Canvas is free software: you can redistribute it and/or modify it under
# the terms of the GNU Affero General Public License as published by the Free
# Software Foundation, version 3 of the License.
#
# Canvas is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE. See the GNU Affero General Public License for more
# details.
#
# You should have received a copy of the GNU Affero General Public License along
# with this program. If not, see <http://www.gnu.org/licenses/>
#
# Seeds a canvas-lms instance with the data canvas-lms-python-client's
# integration tests need. Started from canvas-lms's
# spec/manual_seeding/large_gradebook_seeds.rb and kept under that file's
# AGPL-3.0 license; this copy is the one maintained.
#
# Run it inside the canvas-lms web container:
#   bundle exec rails runner path/to/canvas_seed.rb --help
#
# Only for disposable local or CI instances. Every login it creates uses the
# password "password123", and its API tokens are fixed, guessable strings.
# Never run it against an instance anyone else can reach.
require "colorize"
require "securerandom"

# rubocop:disable RSpec/Output

ACCOUNT = Account.default

class Theme
  THEMES = [
    {
      courses: ["Hyrule Historia 101", "Ocarina of Time Studies", "Breath of the Wild Survival", "Triforce Philosophy"],
      users: ["Link", "Zelda", "Ganondorf", "Mipha", "Daruk", "Urbosa", "Revali", "Impa", "Sidon", "Riju", "Tingle", "Epona", "Beedle", "Hestu", "Purah", "Robbie", "King Rhoam", "Kass", "Paya", "Bokoblin", "Moblin", "Lizalfos", "Lynel", "Ganon", "Midna"],
      assignments: ["Retrieve the Master Sword", "Defeat Ganon", "Find 900 Korok Seeds", "Explore Hyrule Castle", "Tame a Wild Horse", "Cook Dubious Food", "Upgrade the Sheikah Slate", "Climb Sheikah Tower"]
    },
    {
      courses: ["Pokemon Biology 101", "Kanto Region Geography", "Gym Leader Strategies", "Advanced Pokeball Mechanics"],
      users: ["Ash Ketchum", "Misty Waterflower", "Brock Harrison", "Professor Oak", "Gary Oak", "Red", "Blue", "Cynthia", "Steven Stone", "Lance", "Erika", "Sabrina", "Blaine", "Giovanni", "Jessie", "James", "Officer Jenny", "Nurse Joy", "Dawn", "Serena"],
      assignments: ["Catch 10 Wild Pokemon", "Defeat Cerulean Gym", "Complete the Pokedex", "Navigate Rock Tunnel", "Win at the Indigo Plateau", "Evolve Pikachu", "Brew a Super Potion", "Find a Hidden TM"]
    },
    {
      courses: ["Brewing Science 101", "Yeast Fermentation Dynamics", "Hop Agriculture", "Sensory Analysis of Ales"],
      users: ["Ale Smith", "Porter Brown", "Stout Miller", "Pilsner Davis", "Lager Wilson", "Hefeweizen Clark", "Bock Martinez", "Saison Taylor", "Barley Anderson", "Malt Jackson", "Cascade Johnson", "Citra White", "Mosaic Harris"],
      assignments: ["Analyze Mash Temperature", "Calculate Bitterness Units (IBU)", "Yeast Viability Assay", "Dry-Hopping Experiment", "Specific Gravity Measurement", "Bottle Conditioning Test", "Grain Milling Efficiency", "Fermentation Curve Plotting"]
    }
  ].freeze

  DESCRIPTIONS = [
    "Complete this assignment by submitting your work before the specified due date.",
    "Review the assigned materials and submit your solution via the text entry form.",
    "Perform the required tasks and record your findings in this submission.",
    "Collaborate with your peers if needed, but submit your own individual report."
  ].freeze

  def initialize(_unique = false)
    @theme = THEMES.sample
    @user_counter = 0
    @assignment_counter = 0
  end

  def course
    @theme[:courses].sample
  end

  def user
    @user_counter += 1
    base_name = @theme[:users].sample
    "#{base_name} #{@user_counter}"
  end

  def assignment
    @assignment_counter += 1
    base_title = @theme[:assignments].sample
    "#{base_title} (Task #{@assignment_counter})"
  end

  def description
    DESCRIPTIONS.sample
  end
end

module CreateHelpers
  def self.create_user(theme)
    user = User.create!(name: theme.user)
    puts "creating '#{user.name}'".blue
    user.pseudonyms.create!({
                              unique_id: SecureRandom.random_number(10**10).to_s.rjust(10, "0"),
                              account: ACCOUNT,
                              require_password: false,
                              workflow_state: "active"
                            })
    user
  end

  def self.create_users(theme:, count: 1)
    (1..count).map do
      create_user(theme)
    end
  end

  def self.create_course(name: "CS 101", teacher:, account: ACCOUNT)
    course = account.courses.create!(name:, workflow_state: "available")
    puts "creating course: '#{course.name}', id: #{course.id}, account: #{account.name}".red
    puts "taught by: '#{teacher.name}', id: #{teacher.id}".green
    course.enroll_teacher(teacher, enrollment_state: "active", workflow_state: "available")
    course
  end

  def self.enroll_students(users: [], course:, section:, type: "student")
    users.each do |user|
      course.enroll_student(user, section:, allow_multiple_enrollments: true, enrollment_state: "active")
      puts "Enrolling '#{user&.name}' as a #{type} in '#{course&.name}' - 'Section #{section&.name}'".blue
    end
  end

  # Polls are only listed for their owner, so each account admin gets one,
  # with choices and a published session in the course that students answer
  def self.create_polls(course:, students:, account: ACCOUNT)
    account.account_users.active.preload(:user).map(&:user).uniq.each do |admin|
      poll = Polling::Poll.create!(user: admin, question: "Which topic should we review next?")
      choices = ["Review the readings", "Work practice problems", "Hold a Q&A"].each_with_index.map do |text, position|
        poll.poll_choices.create!(text:, position:, is_correct: position.zero?)
      end
      poll_session = poll.poll_sessions.create!(course:, course_section: course.course_sections.first)
      poll_session.publish!
      puts "creating poll id: #{poll.id} for admin '#{admin.name}' in '#{course.name}'".green

      students.each_with_index do |student, index|
        poll_session.poll_submissions.create!(poll:, poll_choice: choices[index % choices.size], user: student)
        puts "  answering poll for '#{student.name}'".blue
      end
    end
  end

  def self.create_quiz_with_submissions(course:, students:)
    quiz = course.quizzes.create!(title: "Checkpoint Quiz", quiz_type: "assignment")
    quiz.quiz_questions.create!(question_data: {
                                  question_name: "Question 1",
                                  question_type: "multiple_choice_question",
                                  question_text: "<p>Which answer is correct?</p>",
                                  points_possible: 10,
                                  answers: [
                                    { text: "This one", weight: 100, id: 1 },
                                    { text: "Not this one", weight: 0, id: 2 }
                                  ]
                                })
    quiz.generate_quiz_data
    quiz.published_at = Time.zone.now
    quiz.workflow_state = "available"
    quiz.save!
    puts "creating quiz: '#{quiz.title}', id: #{quiz.id}".green

    students.each do |student|
      quiz_submission = quiz.generate_submission(student)
      quiz_submission.mark_completed
      Quizzes::SubmissionGrader.new(quiz_submission).grade_submission
      puts "  submitting quiz for '#{student.name}'".blue
    end
  end

  # An LTI 1.3 registration bound to the account, deployed to the account and
  # the course (with course_navigation), plus a resource link and an overlay
  # updated once so it has a version
  def self.create_lti(course:, admin:, account: ACCOUNT)
    registration = Lti::CreateRegistrationService.call(
      account:,
      created_by: admin,
      registration_params: { name: "Seeded LTI 1.3 Tool", admin_nickname: "Seeded Tool", vendor: "Seed Vendor" },
      configuration_params: {
        title: "Seeded LTI 1.3 Tool",
        description: "Seeded LTI 1.3 tool",
        target_link_uri: "http://lti13testtool.docker/launch",
        oidc_initiation_url: "http://lti13testtool.docker/login",
        redirect_uris: ["http://lti13testtool.docker/launch"],
        public_jwk_url: "http://lti13testtool.docker/jwks",
        domain: "lti13testtool.docker",
        scopes: [],
        privacy_level: "public",
        custom_fields: { seeded: "true" },
        placements: [
          {
            placement: "course_navigation",
            enabled: true,
            message_type: "LtiResourceLinkRequest",
            text: "Seeded Tool",
            target_link_uri: "http://lti13testtool.docker/launch?placement=course_navigation"
          }
        ]
      }
    )
    account_deployment = registration.deployments.find_by(context: account) ||
                         registration.new_external_tool(account, current_user: admin)
    # CreateRegistrationService deploys to the account unavailable; make it
    # available so account launch definitions list the tool
    account_deployment.context_controls.where(account:).update_all(available: true)
    course_deployment = registration.new_external_tool(course, current_user: admin)
    control = course_deployment.context_controls.first
    resource_link = Lti::ResourceLink.create_with(course,
                                                  course_deployment,
                                                  { "seeded" => "true" },
                                                  "http://lti13testtool.docker/launch?link=1",
                                                  "Seeded Resource Link")
    overlay = Lti::Overlay.create!(registration:, account:, updated_by: admin, data: { title: "Seeded Overlay" })
    overlay.update!(data: { title: "Seeded Overlay (updated)" })

    puts "creating LTI registration id: #{registration.id}, account deployment: #{account_deployment.id}, " \
         "course deployment: #{course_deployment.id}, context control: #{control&.id}, " \
         "resource link: #{resource_link.id}, overlay: #{overlay.id}".green
  end

  # Gives each observed student submitted, graded and unsubmitted submissions
  # (plus a pending_review essay quiz) in one of their courses. Students that
  # already have graded and submitted work there are skipped, so reruns are
  # no-ops
  def self.vary_observee_submission_states(account: ACCOUNT)
    UserObservationLink.active.where(root_account: account).preload(:student).each do |link|
      student = link.student
      course = student.student_enrollments.active.preload(:course).map(&:course)
                      .find { |c| c.available? && c.assignments.active.exists? }
      unless course
        puts "skipping '#{student.name}' (#{student.id}): no course with assignments".yellow
        next
      end

      states = course.submissions.active.where(user: student).reorder(nil).group(:workflow_state).count
      if states["graded"].to_i.positive? && states["submitted"].to_i.positive?
        puts "skipping '#{student.name}' (#{student.id}) in course #{course.id}: states #{states}".yellow
        next
      end

      teacher = course.teachers.first
      assignments = course.assignments.active.where(submission_types: "online_text_entry").order(:id).first(2)
      assignments.each do |assignment|
        assignment.submit_homework(student, submission_type: "online_text_entry", body: "<p>Seeded submission</p>")
      end
      assignments.first&.grade_student(student, grade: "8", grader: teacher)
      create_pending_review_quiz(course:, student:)

      states = course.submissions.active.where(user: student).reorder(nil).group(:workflow_state).count
      puts "varied '#{student.name}' (#{student.id}) in course #{course.id}: states #{states}".green
    end
  end

  # An essay can't be auto-graded, so a completed attempt leaves the quiz's
  # assignment submission pending_review
  def self.create_pending_review_quiz(course:, student:)
    quiz = course.quizzes.active.find_by(title: "Essay Review Quiz") ||
           course.quizzes.create!(title: "Essay Review Quiz", quiz_type: "assignment")
    if quiz.quiz_questions.empty?
      quiz.quiz_questions.create!(question_data: {
                                    question_name: "Essay",
                                    question_type: "essay_question",
                                    question_text: "<p>Explain your answer.</p>",
                                    points_possible: 10
                                  })
      quiz.generate_quiz_data
      quiz.published_at = Time.zone.now
      quiz.workflow_state = "available"
      quiz.save!
      puts "creating quiz: '#{quiz.title}', id: #{quiz.id}".green
    end

    quiz_submission = quiz.generate_submission(student)
    quiz_submission.submission_data = { "question_#{quiz.quiz_questions.first.id}" => "<p>Seeded essay</p>" }
    quiz_submission.mark_completed
    Quizzes::SubmissionGrader.new(quiz_submission).grade_submission
    puts "  submitting essay quiz for '#{student.name}'".blue
  end

  # Only the hash of a token is stored, so the raw string is fixed in advance
  # to find and reprint it on reruns. That makes it guessable, which is fine
  # only for a disposable instance nobody else can reach
  def self.ensure_dev_token(user, raw:, purpose:)
    unless user.access_tokens.where(crypted_token: AccessToken.hashed_token(raw)).exists?
      user.access_tokens.build(token: raw, purpose:, workflow_state: "active").save!
    end
    raw
  end

  # The fixed login is what makes the lookup idempotent
  def self.ensure_second_admin(account: ACCOUNT)
    admin = Pseudonym.active.find_by(account:, unique_id: "seeded_admin_2")&.user
    unless admin
      admin = User.create!(name: "Seeded Admin 2")
      admin.register!
      admin.pseudonyms.create!(unique_id: "seeded_admin_2",
                               account:,
                               password: "password123",
                               password_confirmation: "password123")
    end
    role = Role.get_built_in_role("AccountAdmin", root_account_id: account.id)
    account_user = account.account_users.find_or_create_by!(user: admin, role:)
    account_user.reactivate if account_user.deleted?
    admin
  end

  # Defaults to the observee of the oldest active observer link, so student
  # and observer tests see the same data
  def self.find_seeded_student(student_id: nil, account: ACCOUNT)
    if student_id
      student = User.find_by(id: student_id)
      unless student&.student_enrollments&.active&.where(root_account_id: account.id)&.exists?
        abort "user #{student_id} has no active student enrollment on account #{account.id}".red
      end
      return student
    end

    UserObservationLink.active.where(root_account: account).order(:id).first&.student ||
      abort("no active observer link on account #{account.id}; pass --student-id".red)
  end

  # The first available course the seeded student is enrolled in
  def self.seeded_course(student_id: nil)
    student = find_seeded_student(student_id:)
    student.student_enrollments.active.preload(:course).map(&:course).find(&:available?) ||
      abort("student #{student.id} has no available course".red)
  end

  # One fixed token per role the integration tests act as, keyed by the
  # environment variable each is read from. The observer and student are the
  # oldest observer link's pair, and the teacher teaches the student's course,
  # so every role sees the same data. The admin is the account's first admin
  def self.ensure_role_tokens(student_id: nil, account: ACCOUNT)
    student = find_seeded_student(student_id:)
    link = UserObservationLink.active.where(root_account: account, student:).order(:id).first
    observer = link&.observer || abort("student #{student.id} has no observer".red)
    teacher = seeded_course(student_id: student.id).teacher_enrollments.active.order(:id).first&.user ||
              abort("student #{student.id}'s course has no teacher".red)
    admin = account.account_users.active.order(:id).first&.user ||
            abort("account #{account.id} has no admin".red)
    second_admin = ensure_second_admin(account:)

    users = {
      "CANVAS_ADMIN_API_TOKEN" => [admin, "admin"],
      "CANVAS_TEACHER_API_TOKEN" => [teacher, "teacher"],
      "CANVAS_API_TOKEN" => [observer, "observer"],
      "CANVAS_STUDENT_API_TOKEN" => [student, "student"],
      "CANVAS_SECOND_ADMIN_API_TOKEN" => [second_admin, "admin2"],
    }
    users.to_h do |name, (user, role)|
      token = ensure_dev_token(user,
                               raw: "canvas_#{role}_dev_token_#{user.id}",
                               purpose: "Canvas #{role.capitalize} #{user.id} API Dev Token")
      [name, { user:, role:, token: }]
    end
  end

  def self.seed_role_tokens(student_id: nil)
    tokens = ensure_role_tokens(student_id:)
    tokens.each_value do |entry|
      puts "#{entry[:role].ljust(9)} #{entry[:user].name} (id #{entry[:user].id})".cyan
    end
    puts "Second admin login: seeded_admin_2 / password123".cyan
    tokens.each { |name, entry| puts "export #{name}=\"#{entry[:token]}\"" }
  end

  # A weighted grading period set on the default term, with one fractional
  # weight. Found by title, so reruns don't add sets. Totals for all grading
  # periods stay displayed so course total scores are still returned
  def self.create_grading_period_set(account: ACCOUNT)
    set = GradingPeriodGroup.active.find_by(root_account: account, title: "Seeded Grading Periods") ||
          GradingPeriodGroup.create!(root_account: account,
                                     title: "Seeded Grading Periods",
                                     weighted: true,
                                     display_totals_for_all_grading_periods: true)
    if set.grading_periods.active.empty?
      year = Time.zone.now.year
      set.grading_periods.create!(title: "First Half", weight: 66.67,
                                  start_date: Time.zone.local(year, 1, 1),
                                  end_date: Time.zone.local(year, 6, 30, 23, 59),
                                  close_date: Time.zone.local(year, 6, 30, 23, 59))
      set.grading_periods.create!(title: "Second Half", weight: 33.33,
                                  start_date: Time.zone.local(year, 7, 1),
                                  end_date: Time.zone.local(year, 12, 31, 23, 59),
                                  close_date: Time.zone.local(year, 12, 31, 23, 59))
    end
    term = account.default_enrollment_term
    term.update!(grading_period_group: set) unless term.grading_period_group_id == set.id
    puts "grading period set id: #{set.id}, periods: #{set.grading_periods.active.pluck(:id)}, term: #{term.id}".green
    set
  end

  # Enables quiz log auditing on the quiz's course and records an answered
  # (list data), a flagged (object data) and a blurred (null data) event on
  # one submission's current attempt. Skipped when they already exist
  def self.create_quiz_submission_events(quiz: Quizzes::Quiz.where(title: "Checkpoint Quiz").order(:id).first)
    course = quiz.context
    course.enable_feature!(:quiz_log_auditing) unless course.feature_enabled?(:quiz_log_auditing)
    quiz_submission = quiz.quiz_submissions.order(:id).first
    question_id = quiz.quiz_questions.first.id.to_s
    scope = quiz_submission.events.where(attempt: quiz_submission.attempt)
    unless scope.where(event_type: "question_flagged").exists?
      [
        ["question_answered", [{ "quiz_question_id" => question_id, "answer" => "1" }]],
        ["question_flagged", { "quiz_question_id" => question_id, "flagged" => true }],
        ["page_blurred", nil]
      ].each_with_index do |(event_type, event_data), index|
        quiz_submission.events.create!(event_type:,
                                       event_data:,
                                       attempt: quiz_submission.attempt,
                                       created_at: Time.zone.now + index.seconds)
      end
    end
    puts "quiz events: course #{course.id}, quiz #{quiz.id}, submission #{quiz_submission.id}, " \
         "events #{scope.order(:created_at).pluck(:id, :event_type)}".green
  end

  # Without a grading scheme computed_current_grade is always nil; enabling
  # it with no standard selects Canvas's default letter scheme
  def self.enable_grading_scheme(student_id: nil)
    student = find_seeded_student(student_id:)
    student.student_enrollments.active.preload(:course).each do |enrollment|
      course = enrollment.course
      course.update!(grading_standard_enabled: true) unless course.grading_standard_enabled?
      enrollment.reload
      puts "course '#{course.name}' (#{course.id}) for '#{student.name}' (#{student.id}): " \
           "grade #{enrollment.computed_current_grade.inspect}, score #{enrollment.computed_current_score.inspect}".green
    end
  end

  # A course media object (its before_create hook adds the media attachment
  # the course listing reads) with a Spanish subtitles track. Owned by the
  # second admin and found by media id, so reruns add nothing. Dev has no
  # Kaltura, so media_sources can't be seeded
  def self.create_media_object(course: Course.find(5))
    owner = ensure_second_admin
    media_object = MediaObject.by_media_id("m-seeded-media-1").first ||
                   MediaObject.create!(media_id: "m-seeded-media-1",
                                       media_type: "video",
                                       title: "Seeded Media",
                                       user: owner,
                                       context: course)
    track = media_object.media_tracks.find_by(locale: "es") ||
            media_object.media_tracks.create!(kind: "subtitles",
                                              locale: "es",
                                              user: owner,
                                              content: "WEBVTT\n\n00:00:00.000 --> 00:00:01.250\nHola")
    puts "media object id: #{media_object.id}, media_id: #{media_object.media_id}, " \
         "attachment: #{media_object.attachment_id}, track: #{track.id}, course: #{course.id}".green
  end

  # A course rubric used for grading one of the course's assignments. Found
  # by title, so reruns add nothing
  def self.create_rubric_location(course: Course.find(5))
    rubric = course.rubrics.active.find_by(title: "Seeded Rubric") ||
             course.rubrics.create!(title: "Seeded Rubric",
                                    user: course.teachers.first,
                                    data: [{ description: "Quality",
                                             points: 10,
                                             id: "crit1",
                                             ratings: [{ description: "Full", points: 10, id: "rat1" },
                                                       { description: "None", points: 0, id: "rat2" }] }],
                                    points_possible: 10)
    assignment = course.assignments.active.order(:id).first
    unless rubric.rubric_associations.active.where(association_object: assignment).exists?
      rubric.associate_with(assignment, course, purpose: "grading")
    end
    puts "rubric id: #{rubric.id}, course: #{course.id}, assignment: #{assignment.id}".green
  end

  # A rubric in the root account itself; course rubrics aren't listed there.
  # Found by title, so reruns add nothing
  def self.create_account_rubric(account: ACCOUNT)
    rubric = account.rubrics.active.find_by(title: "Seeded Account Rubric") ||
             account.rubrics.create!(title: "Seeded Account Rubric",
                                     user: account.account_users.active.order(:id).first.user,
                                     data: [{ description: "Quality",
                                              points: 10,
                                              id: "crit1",
                                              ratings: [{ description: "Full", points: 10, id: "rat1" },
                                                        { description: "None", points: 0, id: "rat2" }] }],
                                     points_possible: 10)
    puts "account rubric id: #{rubric.id}, account: #{account.id}".green
  end

  # Account calendars are hidden by default, and hidden ones aren't listed
  # even for an admin who may change their visibility
  def self.show_account_calendar(account: ACCOUNT)
    account.update!(account_calendar_visible: true) unless account.account_calendar_visible
    puts "account calendar visible: account #{account.id}".green
  end

  # Links a second student in the course to the seeded student's observer, so
  # the observer's lists have more than one observee. The link is newer than
  # the seeded student's, so the role tokens keep picking the same pair. The
  # fixed login is what makes the lookup idempotent
  def self.create_second_observee(course:, observer:, account: ACCOUNT)
    student = Pseudonym.active.find_by(account:, unique_id: "seeded_observee_2")&.user
    unless student
      student = User.create!(name: "Seeded Second Observee")
      student.register!
      student.pseudonyms.create!(unique_id: "seeded_observee_2",
                                 account:,
                                 password: "password123",
                                 password_confirmation: "password123")
    end
    course.enroll_student(student, enrollment_state: "active")
    link = UserObservationLink.create_or_restore(observer:, student:, root_account: account)
    puts "second observee #{student.id}, observer #{observer.id}, link #{link.id}".green
  end

  # Canvas lists appointment groups as manageable only through a course
  # enrollment, never through an account admin role, so the admin also
  # teaches the course. The enrollment is newer than the course teacher's,
  # so the teacher token keeps picking that teacher. Reruns reuse it
  def self.enroll_admin_as_teacher(course:, admin:)
    enrollment = course.enroll_teacher(admin, enrollment_state: "active")
    puts "admin #{admin.id} teaches course #{course.id}, enrollment #{enrollment.id}".green
  end

  # A published module with one assignment item that must be submitted, so
  # the course is module based and bulk user progress has data. Found by
  # name, so reruns add nothing
  def self.create_module_progress(course: Course.find(5))
    mod = course.context_modules.not_deleted.find_by(name: "Seeded Module") ||
          course.context_modules.create!(name: "Seeded Module", workflow_state: "active")
    tag = mod.content_tags.not_deleted.first ||
          mod.add_item({ type: "assignment", id: course.assignments.active.order(:id).first.id })
    if mod.completion_requirements.blank?
      mod.completion_requirements = [{ id: tag.id, type: "must_submit" }]
      mod.save!
    end
    course.touch
    course.students.each { |student| mod.evaluate_for(student) }
    puts "module id: #{mod.id}, item: #{tag.id}, course: #{course.id}, " \
         "progressions: #{mod.context_module_progressions.count}".green
  end

  # Turns on course pacing for the course with a published course pace.
  # Found by its course-level scope, so reruns add nothing
  def self.create_course_pacing(course: Course.find(5))
    unless course.enable_course_paces
      course.enable_course_paces = true
      course.save!
    end
    pace = course.course_paces.not_deleted.find_by(course_section_id: nil, user_id: nil) ||
           course.course_paces.create!(workflow_state: "active", hard_end_dates: false,
                                       published_at: Time.current, time_to_complete_calendar_days: 20)
    puts "course pace id: #{pace.id}, course: #{course.id}, pacing: #{course.enable_course_paces}".green
  end

  # An in-progress conversation batch for one admin, by default the second;
  # Canvas lists only the caller's own batches. Its delivery job is skipped
  # so it stays "created" and is listed as running. Found by subject, so
  # reruns add nothing
  def self.create_conversation_batch(course: Course.find(5), admin: ensure_second_admin)
    batch = admin.conversation_batches.in_progress.find_by(subject: "Seeded Batch")
    unless batch
      recipients = course.students.order(:id).first(2)
      message = Conversation.build_message(admin, "Seeded batch message")
      message.save!
      batch = ConversationBatch.new
      batch.define_singleton_method(:queue_delivery) { nil }
      batch.root_conversation_message = message
      batch.user_id = admin.id
      batch.recipient_ids = recipients.map(&:id)
      batch.context = course
      batch.subject = "Seeded Batch"
      batch.tags = []
      batch.group = false
      batch.save!
    end
    puts "conversation batch id: #{batch.id}, state: #{batch.workflow_state}, user: #{admin.id}".green
  end

  # A course topic with a root entry that has a file and a reply, plus a
  # deleted root entry. Found by title, so reruns add nothing
  def self.create_discussion_entries(course: Course.find(5))
    teacher = course.teachers.first
    student = course.students.order(:id).first
    topic = course.discussion_topics.active.find_by(title: "Seeded entries topic")
    unless topic
      topic = course.discussion_topics.create!(title: "Seeded entries topic", message: "<p>Discuss</p>", user: teacher)
      topic.publish! unless topic.published?
      notes = Tempfile.new(["seeded_notes", ".txt"])
      notes.write("Seeded notes")
      notes.rewind
      file = Attachment.create!(context: course,
                                filename: "seeded_notes.txt",
                                display_name: "seeded_notes.txt",
                                content_type: "text/plain",
                                uploaded_data: Rack::Test::UploadedFile.new(notes.path, "text/plain"))
      root = topic.discussion_entries.create!(message: "<p>Seeded root entry</p>", user: student, attachment: file)
      topic.discussion_entries.create!(message: "<p>Seeded reply</p>", user: teacher, parent_entry: root)
      topic.discussion_entries.create!(message: "<p>Seeded deleted entry</p>", user: student).destroy
    end
    entries = topic.discussion_entries.order(:id)
    puts "discussion topic id: #{topic.id}, course: #{course.id}, entries: " \
         "#{entries.map { |e| "#{e.id}(#{e.workflow_state}#{", parent #{e.parent_id}" if e.parent_id})" }.join(", ")}".green
  end

  # An assignment due soon (a planner item and submitting todo for the
  # student), a second student's ungraded submission (a grading todo for the
  # teacher) and a planner note. Found by title, so reruns add nothing
  def self.create_todo_items(student_id: nil)
    student = find_seeded_student(student_id:)
    course = student.student_enrollments.active.preload(:course).map(&:course).find(&:available?)
    teacher = course.teachers.first
    assignment = course.assignments.active.find_by(title: "Seeded todo assignment") ||
                 course.assignments.create!(title: "Seeded todo assignment",
                                            due_at: 3.days.from_now,
                                            submission_types: "online_text_entry",
                                            grading_type: "points",
                                            points_possible: 10,
                                            workflow_state: "published")
    other = course.students.where.not(id: student.id).order(:id).first
    submission = assignment.submissions.find_by(user: other)
    unless submission&.submitted_at
      submission = assignment.submit_homework(other, submission_type: "online_text_entry", body: "<p>Seeded todo</p>")
    end
    note = PlannerNote.active.find_by(user: student, title: "Seeded planner note") ||
           PlannerNote.create!(user: student, title: "Seeded planner note", details: "Seeded",
                               todo_date: 2.days.from_now)
    override = PlannerOverride.find_by(user: student, plannable: note) ||
               PlannerOverride.create!(user: student, plannable: note, marked_complete: false)
    puts "planner override #{override.id} on note #{note.id}".green
    puts "todo items: course #{course.id}, teacher #{teacher.id}, student #{student.id}, " \
         "assignment #{assignment.id} (due #{assignment.due_at.to_date}), " \
         "submission #{submission.id} by #{other.id}, planner note #{note.id}".green
    puts "query planner items from #{Time.zone.today} to #{(assignment.due_at + 1.day).to_date}".green
  end

  # A course audit event for the course, and a login event for the second
  # admin (so captures don't need user 1). Skipped when they already exist
  def self.create_audit_events(course: Course.find(5))
    admin = ensure_second_admin
    unless Auditors::ActiveRecord::CourseRecord.where(course_id: course.id).exists?
      Auditors::Course.record_updated(course, admin, { "name" => [course.name, "#{course.name} (renamed)"] }, source: :api)
    end
    pseudonym = admin.pseudonyms.active.first
    unless Auditors::ActiveRecord::AuthenticationRecord.where(user_id: admin.id).exists?
      Auditors::Authentication.record(pseudonym, "login")
    end
    puts "course #{course.id} events: #{Auditors::ActiveRecord::CourseRecord.where(course_id: course.id).count}, " \
         "admin #{admin.id} login events: #{Auditors::ActiveRecord::AuthenticationRecord.where(user_id: admin.id).count}".green
  end

  # Runs one piece of --contract-data on its own, so that data a plugin or
  # feature blocks is reported instead of stopping the rest
  def self.contract_step(name)
    ActiveRecord::Base.transaction { puts "#{name}: #{yield}".green }
  rescue => e
    puts "UNSEEDABLE #{name}: #{e.class} #{e.message.truncate(120)}".red
  end

  # Data for GET contract checks that no other option creates, on the courses
  # the role tokens are enrolled in. Found by name, so reruns add nothing. No
  # step changes existing grades or due dates: the late policy has deductions
  # off and the override is on its own assignment.
  def self.create_contract_data_for(course)
    teacher = course.teacher_enrollments.active.order(:id).first.user
    student = course.student_enrollments.active.order(:id).first.user
    section = course.course_sections.active.order(:id).first
    soon = 1.month.from_now

    contract_step("group") do
      category = course.group_categories.active.find_by(name: "Seeded Group Set") ||
                 course.group_categories.create!(name: "Seeded Group Set")
      group = course.groups.active.find_by(name: "Seeded Group") ||
              course.groups.create!(name: "Seeded Group", group_category: category)
      group.add_user(student, "accepted") unless group.group_memberships.where(user_id: student.id).exists?
      "category #{category.id}, group #{group.id}"
    end
    contract_step("page") do
      page = course.wiki_pages.not_deleted.find_by(title: "Seeded Page") ||
             course.wiki_pages.create!(title: "Seeded Page", body: "<p>Seeded</p>", workflow_state: "active", user: teacher)
      "page #{page.id}"
    end
    contract_step("file") do
      file = course.attachments.not_deleted.find_by(display_name: "seeded.txt") ||
             Tempfile.create("seeded") do |data|
               data.write("seeded")
               data.rewind
               course.attachments.create!(
                 display_name: "seeded.txt",
                 folder: Folder.root_folders(course).first,
                 uploaded_data: ActionDispatch::Http::UploadedFile.new(tempfile: data, filename: "seeded.txt", type: "text/plain")
               )
             end
      "file #{file.id}"
    end
    contract_step("rubric") { create_rubric_location(course:) }
    contract_step("media object") { create_media_object(course:) }
    contract_step("module") { create_module_progress(course:) }
    contract_step("discussion") { create_discussion_entries(course:) }
    contract_step("not graded assignment") do
      assignment = course.assignments.active.find_by(title: "Seeded Not Graded") ||
                   course.assignments.create!(title: "Seeded Not Graded", grading_type: "not_graded",
                                              submission_types: "not_graded", workflow_state: "published")
      "assignment #{assignment.id}"
    end
    contract_step("discussion submission") do
      posters = [student, *course.observer_enrollments.active.filter_map(&:associated_user)].uniq
      topic = course.discussion_topics.active.find_by(title: "Seeded Graded Discussion")
      unless topic
        assignment = course.assignments.create!(title: "Seeded Graded Discussion", submission_types: "discussion_topic",
                                                points_possible: 10, workflow_state: "published")
        topic = course.discussion_topics.create!(title: "Seeded Graded Discussion", message: "<p>Discuss</p>",
                                                 user: teacher, assignment:, workflow_state: "active")
      end
      posters.each do |poster|
        next if topic.discussion_entries.active.where(user: poster).exists?

        topic.discussion_entries.create!(message: "<p>Seeded post</p>", user: poster)
      end
      states = topic.assignment.submissions.where(user: posters).pluck(:submission_type, :workflow_state).uniq
      "topic #{topic.id}, assignment #{topic.assignment.id}, submissions #{states}"
    end
    contract_step("calendar event") do
      event = course.calendar_events.active.find_by(title: "Seeded Event") ||
              course.calendar_events.create!(title: "Seeded Event", start_at: soon, end_at: soon + 1.hour, workflow_state: "active")
      "event #{event.id}"
    end
    contract_step("appointment group") do
      title = "Seeded appointment group #{course.id}"
      group = AppointmentGroup.where.not(workflow_state: "deleted").find_by(title:) ||
              AppointmentGroup.create!(title:, contexts: [course], new_appointments: [[soon, soon + 1.hour]])
      group.publish! unless group.workflow_state == "active"
      "appointment group #{group.id}"
    end
    contract_step("conversation") do
      found = student.all_conversations.joins(:conversation).find_by(conversations: { subject: "Seeded conversation" })
      unless found
        found = student.initiate_conversation([teacher], false, subject: "Seeded conversation", context_type: "Course", context_id: course.id)
        found.add_message("Seeded message", root_account_id: course.root_account_id)
      end
      "conversation #{found.conversation_id}, sender #{student.id}"
    end
    contract_step("late policy") do
      policy = course.late_policy ||
               course.create_late_policy!(late_submission_deduction_enabled: false, missing_submission_deduction_enabled: false)
      "late policy #{policy.id}"
    end
    contract_step("course catalog") do
      course.update!(indexed: true) unless course.indexed
      "indexed #{course.id}"
    end
    contract_step("bookmark") do
      [teacher, student].each do |user|
        Bookmarks::Bookmark.where(user_id: user.id, name: "Seeded Bookmark").first_or_create!(url: "/courses/#{course.id}")
      end
      "bookmarks #{Bookmarks::Bookmark.where(name: "Seeded Bookmark").count}"
    end
    contract_step("eportfolio") do
      portfolio = student.eportfolios.active.find_by(name: "Seeded Portfolio") ||
                  student.eportfolios.create!(name: "Seeded Portfolio")
      "eportfolio #{portfolio.id}"
    end
    contract_step("question bank") do
      bank = course.assessment_question_banks.active.find_by(title: "Seeded Bank") ||
             course.assessment_question_banks.create!(title: "Seeded Bank")
      if bank.assessment_questions.active.empty?
        bank.assessment_questions.create!(question_data: { question_name: "Seeded", question_text: "Seeded?", question_type: "true_false_question",
                                                           answers: [{ text: "True", weight: 100 }, { text: "False", weight: 0 }] })
      end
      "bank #{bank.id}"
    end
    contract_step("outcome") do
      root = course.root_outcome_group
      group = root.child_outcome_groups.active.find_by(title: "Seeded Outcomes") ||
              root.child_outcome_groups.create!(title: "Seeded Outcomes", context: course)
      outcome = course.created_learning_outcomes.active.find_by(short_description: "Seeded Outcome") ||
                course.created_learning_outcomes.create!(short_description: "Seeded Outcome")
      group.add_outcome(outcome)
      "outcome group #{group.id}, outcome #{outcome.id}"
    end
    contract_step("content migration") do
      migration = course.content_migrations.find_by(migration_type: "common_cartridge_importer") ||
                  course.content_migrations.create!(migration_type: "common_cartridge_importer", user: teacher, workflow_state: "imported")
      migration.add_warning("Seeded issue") if migration.migration_issues.empty?
      "migration #{migration.id}"
    end
    contract_step("quiz group") do
      quiz = course.quizzes.active.order(:id).first
      group = quiz.quiz_groups.find_by(name: "Seeded Quiz Group") ||
              quiz.quiz_groups.create!(name: "Seeded Quiz Group", pick_count: 1, question_points: 1)
      "quiz group #{group.id}"
    end
    contract_step("assignment override") do
      assignment = course.assignments.active.find_by(title: "Seeded Override Assignment") ||
                   course.assignments.create!(title: "Seeded Override Assignment", workflow_state: "published", points_possible: 10)
      override = assignment.assignment_overrides.active.first ||
                 assignment.assignment_overrides.create!(set: section, due_at: soon, due_at_overridden: true)
      "override #{override.id}"
    end
    contract_step("gradebook column") do
      column = course.custom_gradebook_columns.active.find_by(title: "Seeded Column") ||
               course.custom_gradebook_columns.create!(title: "Seeded Column")
      column.custom_gradebook_column_data.where(user_id: student.id).first_or_create!(content: "Seeded")
      "column #{column.id}"
    end
    contract_step("grading standard") do
      standard = course.grading_standards.active.find_by(title: "Seeded Scheme") ||
                 course.grading_standards.create!(title: "Seeded Scheme", data: [["Pass", 0.5], ["Fail", 0.0]], workflow_state: "active")
      "grading standard #{standard.id}"
    end
    contract_step("blackout date") do
      blackout = BlackoutDate.find_by(context: course, event_title: "Seeded Blackout") ||
                 BlackoutDate.create!(context: course, event_title: "Seeded Blackout", start_date: 6.months.from_now, end_date: 6.months.from_now)
      "blackout #{blackout.id}"
    end
    contract_step("poll") do
      poll = teacher.polls.find_by(question: "Seeded Poll") || teacher.polls.create!(question: "Seeded Poll")
      poll.poll_choices.create!(text: "Yes", is_correct: true, position: 1) if poll.poll_choices.empty?
      "poll #{poll.id}"
    end
    contract_step("planner note") do
      [teacher, student].each do |user|
        note = user.planner_notes.active.find_by(title: "Seeded Note") || user.planner_notes.create!(title: "Seeded Note", todo_date: soon)
        PlannerOverride.where(plannable: note, user:).first_or_create!(marked_complete: false)
      end
      "planner notes for #{teacher.id}, #{student.id}"
    end
  end

  def self.create_contract_data(account: ACCOUNT, courses: [Course.find(2), Course.find(5)])
    admin = account.account_users.active.order(:id).first.user
    contract_step("course catalog setting") do
      unless account.settings[:enable_course_catalog]
        account.settings[:enable_course_catalog] = true
        account.save!
      end
      "enabled on #{account.id}, indexed courses: #{Course.where(indexed: true).count}"
    end
    contract_step("account notification") do
      notice = account.announcements.find_by(subject: "Seeded Notice") ||
               account.announcements.create!(subject: "Seeded Notice", message: "Seeded", user: admin,
                                             start_at: 1.day.ago, end_at: 1.year.from_now)
      "notification #{notice.id}"
    end
    contract_step("sis import") do
      batch = account.sis_batches.find_by(workflow_state: "imported_with_messages") ||
              account.sis_batches.create!(user: admin, workflow_state: "imported_with_messages", progress: 100, data: {})
      batch.sis_batch_errors.create!(root_account: account, file: "seeded.csv", message: "Seeded") if batch.sis_batch_errors.empty?
      "sis import #{batch.id}"
    end
    courses.each { |course| create_contract_data_for(course) }
  end

  # The default seed (a course, its teacher and students, five observers,
  # assignments, polls, a quiz and an LTI tool). Each run adds a new course
  def self.seed_course_data(generate_for: :speedgrader)
    student_count = (generate_for == :speedgrader) ? 50 : 400
    assignment_count = (generate_for == :speedgrader) ? 50 : 200

    puts((generate_for == :speedgrader) ? "SpeedGrader".yellow : "Gradebook".yellow)
    puts "Student Count = #{student_count}".red
    puts "Assignment Count = #{assignment_count}".red

    theme = Theme.new(generate_for == :speedgrader)

    teacher = create_user(theme)
    teacher.transaction do
      teacher.workflow_state = "registered"
      teacher.save!

      course = create_course name: theme.course, teacher:, account: ACCOUNT
      students = create_users theme:, count: student_count

      enroll_students users: students, course:, section: course.course_sections.first
      # Create a parent for the first few students
      students.first(5).each_with_index do |stu, idx|
        parent = User.create!(name: "Parent of #{stu.name}")
        parent.register!
        pseudonym = parent.pseudonyms.create!(
          unique_id: SecureRandom.random_number(10**10).to_s.rjust(10, "0"),
          account: ACCOUNT,
          password: "password123",
          password_confirmation: "password123"
        )

        UserObservationLink.create_or_restore(
          observer: parent,
          student: stu,
          root_account: ACCOUNT
        )

        token = parent.access_tokens.build(
          token: "canvas_parent_dev_token_#{pseudonym.unique_id}",
          purpose: "Canvas Parent #{pseudonym.unique_id} API Dev Token",
          workflow_state: "active"
        )
        token.save!

        puts "Created Parent: '#{parent.name}' (observer for '#{stu.name}')".yellow
        puts "  Email:    #{pseudonym.unique_id}".blue
        puts "  Password: password123".blue
        puts "  Token:    #{token.full_token}".cyan
      end

      due_ats = [1.year.ago, 8.months.ago, 2.months.ago, 1.month.from_now, 5.months.from_now]
      assignment_count.times do
        new_title = theme.assignment
        course.assignments.create!(
          title: new_title,
          due_at: due_ats.sample,
          description: theme.description,
          submission_types: "online_text_entry",
          grading_type: "points",
          points_possible: 10
        )
        puts "creating assignment: '#{new_title}'".green
      end

      create_polls(course:, students: students.first(3))
      create_quiz_with_submissions(course:, students: students.first(5))
      create_lti(course:, admin: ACCOUNT.account_users.active.first.user)

      puts "Done!"
    end
  end

  # Runs one step of --all, naming it first so a failure says where it stopped
  def self.all_step(name, transaction: true, &)
    puts "== #{name}".yellow
    transaction ? ActiveRecord::Base.transaction(&) : yield
  end

  # Every mode the integration tests depend on, in dependency order, against
  # the seeded student's course, so it works on a database that has only had
  # db:initial_setup. The default seed runs only while no observer link
  # exists, so a rerun adds nothing. Returns the role tokens
  def self.seed_all(student_id: nil, account: ACCOUNT)
    if UserObservationLink.active.where(root_account: account).exists?
      puts "== default seed: skipped, observers already seeded".yellow
    else
      all_step("default seed", transaction: false) { seed_course_data }
    end
    course = seeded_course(student_id:)
    tokens = all_step("tokens") { ensure_role_tokens(student_id:, account:) }
    all_step("grading scheme") { enable_grading_scheme(student_id:) }
    all_step("audit data") do
      create_grading_period_set(account:)
      create_quiz_submission_events(quiz: course.quizzes.where(title: "Checkpoint Quiz").order(:id).first)
    end
    all_step("media objects") { create_media_object(course:) }
    all_step("rubric locations") { create_rubric_location(course:) }
    all_step("module progress") { create_module_progress(course:) }
    all_step("course pacing") { create_course_pacing(course:) }
    all_step("conversation batch") do
      create_conversation_batch(course:)
      create_conversation_batch(course:, admin: tokens.fetch("CANVAS_ADMIN_API_TOKEN")[:user])
    end
    all_step("discussion entries") { create_discussion_entries(course:) }
    all_step("audit events") { create_audit_events(course:) }
    all_step("todo items") { create_todo_items(student_id:) }
    all_step("contract data", transaction: false) { create_contract_data(account:, courses: [course]) }
    all_step("account rubric") { create_account_rubric(account:) }
    all_step("account calendar") { show_account_calendar(account:) }
    all_step("second observee") { create_second_observee(course:, observer: tokens.fetch("CANVAS_API_TOKEN")[:user], account:) }
    all_step("admin teaches") { enroll_admin_as_teacher(course:, admin: tokens.fetch("CANVAS_ADMIN_API_TOKEN")[:user]) }
    tokens
  end

  # Writes CANVAS_BASE_URL and the role tokens the integration tests read as
  # plain NAME=value lines
  def self.write_env_file(path, tokens:, base_url:)
    names = %w[CANVAS_ADMIN_API_TOKEN CANVAS_TEACHER_API_TOKEN CANVAS_API_TOKEN CANVAS_STUDENT_API_TOKEN]
    lines = ["CANVAS_BASE_URL=#{base_url}"] + names.map { |name| "#{name}=#{tokens.fetch(name)[:token]}" }
    File.write(path, lines.join("\n") + "\n")
    puts "wrote #{lines.size} variables to #{path}".green
  end
end

# =========================== End Function Definitions =========================

generate_for = :speedgrader
opts = OptionParser.new
opts.on("-g", "--gradebook", "generate data for gradebook") do
  generate_for = :gradebook
end
opts.on("--observee-states", "vary existing observees' submission states") do
  generate_for = :observee_states
end
opts.on("--tokens", "create or reprint a token for each role (admin, teacher, observer, student, second admin)") do
  generate_for = :tokens
end
student_id = nil
opts.on("--grading-scheme", "enable the default grading scheme on the student's courses") do
  generate_for = :grading_scheme
end
opts.on("--audit-data", "seed a grading period set and quiz submission events") do
  generate_for = :audit_data
end
opts.on("--media-objects", "seed a course media object with a subtitles track") do
  generate_for = :media_objects
end
opts.on("--rubric-locations", "seed a course rubric associated with an assignment") do
  generate_for = :rubric_locations
end
opts.on("--module-progress", "seed a module with a completion requirement") do
  generate_for = :module_progress
end
opts.on("--course-pacing", "enable course pacing with a published course pace") do
  generate_for = :course_pacing
end
opts.on("--conversation-batch", "seed an in-progress conversation batch") do
  generate_for = :conversation_batch
end
opts.on("--discussion-entries", "seed a course discussion topic with entries, a reply and a deleted entry") do
  generate_for = :discussion_entries
end
opts.on("--audit-events", "seed a course audit event and a second admin login event") do
  generate_for = :audit_events
end
opts.on("--todo-items", "seed a due-soon assignment, an ungraded submission and a planner note") do
  generate_for = :todo_items
end
opts.on("--contract-data", "seed data for the client's GET contract test") do
  generate_for = :contract_data
end
run_all = false
env_file = nil
base_url = ENV.fetch("CANVAS_BASE_URL", "http://localhost:3000")
opts.on("--all", "run every mode the integration tests need, in order (safe to rerun)") do
  run_all = true
end
opts.on("--env-file PATH", "with --all: write CANVAS_BASE_URL and the role tokens to PATH") do |path|
  env_file = path
end
opts.on("--base-url URL", "with --env-file: the CANVAS_BASE_URL to write (default: $CANVAS_BASE_URL or #{base_url})") do |url|
  base_url = url
end
opts.on("--student-id ID", Integer, "student for --tokens/--grading-scheme/--todo-items (default: oldest observee)") do |id|
  student_id = id
end
opts.on_tail("-h", "--help", "Show this message") do
  puts opts
  exit
end
opts.parse(ARGV)
abort "--env-file needs --all".red if env_file && !run_all

if run_all
  tokens = CreateHelpers.seed_all(student_id:)
  CreateHelpers.write_env_file(env_file, tokens:, base_url:) if env_file
  puts "Done!"
  exit
end

if generate_for == :observee_states
  ActiveRecord::Base.transaction { CreateHelpers.vary_observee_submission_states }
  puts "Done!"
  exit
end

if generate_for == :tokens
  ActiveRecord::Base.transaction { CreateHelpers.seed_role_tokens(student_id:) }
  exit
end

if generate_for == :grading_scheme
  ActiveRecord::Base.transaction { CreateHelpers.enable_grading_scheme(student_id:) }
  exit
end

if generate_for == :audit_data
  ActiveRecord::Base.transaction do
    CreateHelpers.create_grading_period_set
    CreateHelpers.create_quiz_submission_events
  end
  exit
end

if generate_for == :media_objects
  ActiveRecord::Base.transaction { CreateHelpers.create_media_object }
  exit
end

if generate_for == :rubric_locations
  ActiveRecord::Base.transaction { CreateHelpers.create_rubric_location }
  exit
end

if generate_for == :todo_items
  ActiveRecord::Base.transaction { CreateHelpers.create_todo_items(student_id:) }
  exit
end

if generate_for == :module_progress
  ActiveRecord::Base.transaction { CreateHelpers.create_module_progress }
  exit
end

if generate_for == :course_pacing
  ActiveRecord::Base.transaction { CreateHelpers.create_course_pacing }
  exit
end

if generate_for == :conversation_batch
  ActiveRecord::Base.transaction { CreateHelpers.create_conversation_batch }
  exit
end

if generate_for == :discussion_entries
  ActiveRecord::Base.transaction { CreateHelpers.create_discussion_entries }
  exit
end

if generate_for == :contract_data
  CreateHelpers.create_contract_data
  exit
end

if generate_for == :audit_events
  ActiveRecord::Base.transaction { CreateHelpers.create_audit_events }
  exit
end
CreateHelpers.seed_course_data(generate_for:)

# rubocop:enable RSpec/Output
