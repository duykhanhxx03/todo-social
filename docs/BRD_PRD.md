Dưới đây là bản **BRD + PRD hoàn chỉnh** theo format có thể copy thẳng vào Confluence, Notion hoặc Google Docs để dùng làm tài liệu nội bộ cho Product, BA, UX, Flutter, Backend và QA.

Tôi giữ tên dự án tạm là **Social Accountability Todo App**. Nếu sau này chốt branding, chỉ cần thay tên mà không ảnh hưởng logic tài liệu.

---

# BRD + PRD

## Social Accountability Todo App

Phiên bản: 1.0
Trạng thái: Draft for MVP Scoping
Ngày: 11/04/2026
Prepared by: BA / Product
Tech stack định hướng: Flutter mobile cross-platform, Spring Boot backend, email authentication

---

# 0. Thông tin tài liệu

## 0.1. Mục đích tài liệu

Tài liệu này gồm hai phần:

- **BRD (Business Requirements Document)**: mô tả bài toán kinh doanh, mục tiêu, giá trị, phạm vi, stakeholder, KPI, rủi ro và các yêu cầu nghiệp vụ cấp cao.
- **PRD (Product Requirements Document)**: mô tả chi tiết sản phẩm, tính năng, logic hệ thống, hành vi người dùng, business rules, acceptance criteria, phi chức năng, tracking và roadmap.

## 0.2. Định nghĩa thuật ngữ

**Task Template**: mẫu task/habit, ví dụ “Đi gym lúc 6:00 mỗi ngày”.

**Task Occurrence**: một lần thực thi cụ thể của task, ví dụ “Đi gym ngày 12/04”.

**Failure Event**: sự kiện thất bại đã được publish lên lớp social khi một occurrence không hoàn thành đúng hạn.

**Main Streak**: streak chính của người dùng ở cấp toàn ứng dụng.

**Revive Streak**: cơ chế khôi phục Main Streak sau khi mất streak, thông qua rewarded ad, nhưng không xóa lịch sử fail.

**Quick Reaction**: reaction preset được bạn bè thả từ notification hoặc trong app.

**Selected Friends**: tập bạn bè mà user chọn để nhận social accountability cho từng task.

**Sensitive Task**: task nhạy cảm, cần ẩn title thật khỏi lock screen hoặc social feed, thay bằng alias/generic text.

## 0.3. Revision history

v1.0 – Initial BRD/PRD draft

---

# PHẦN I – BRD (Business Requirements Document)

# 1. Executive Summary

Social Accountability Todo App là một ứng dụng quản lý task/habit trên mobile có cơ chế accountability xã hội. Khác với app todo truyền thống, khi người dùng không hoàn thành task đúng hạn, hệ thống sẽ phát sinh một sự kiện thất bại và notify cho bạn bè đã được chọn trước đó. Bạn bè có thể react ngay từ thanh thông báo và xem lại các sự kiện này dưới dạng feed trong app.

Ứng dụng kết hợp bốn trụ cột chính:

1. **Task management** để lập kế hoạch và theo dõi việc làm.
2. **Social accountability** để tạo áp lực xã hội vừa đủ.
3. **Streak & gamification** để duy trì động lực dài hạn.
4. **Rewarded revive** để monetization gắn trực tiếp vào core loop.

Mục tiêu kinh doanh là tạo ra một sản phẩm có retention tốt hơn app todo thông thường bằng cách biến hành vi hoàn thành hoặc thất bại thành một trải nghiệm có phản hồi xã hội, dễ quay lại và có lý do mở app hằng ngày.

---

# 2. Bối cảnh và bài toán kinh doanh

## 2.1. Bối cảnh

Các ứng dụng todo/habit phổ biến hiện nay thường cho phép người dùng tạo task, reminder, checklist và theo dõi completion. Tuy nhiên, nhiều người vẫn bỏ app sau một thời gian ngắn vì thiếu hậu quả thực sự khi không hoàn thành task. Reminder chỉ tạo nhắc nhớ, không tạo sức ép hành vi đủ mạnh.

## 2.2. Bài toán

Người dùng có nhu cầu:

- muốn duy trì kỷ luật cá nhân,
- muốn có động lực ngoài bản thân,
- muốn có cảm giác “có người biết” khi mình fail,
- muốn streak đủ có giá trị nhưng vẫn có cơ chế cứu vãn hữu hạn.

Bài toán kinh doanh đặt ra là:
**Làm sao biến một app todo thành một hệ thống accountability xã hội có khả năng giữ chân người dùng tốt hơn, đồng thời tạo nền tảng monetization tự nhiên?**

## 2.3. Cơ hội

Thị trường productivity có rất nhiều app tập trung vào self-management, nhưng ít app kết hợp hiệu quả giữa:

- todo/habit,
- social graph,
- notification-based interactions,
- fail-centered feed,
- revive loop bằng rewarded ads.

Điểm khác biệt này tạo cơ hội định vị sản phẩm như một **social accountability app**, không đơn thuần là một todo app.

---

# 3. Mục tiêu kinh doanh

## 3.1. Mục tiêu ngắn hạn

- Tạo MVP có thể validate nhu cầu social accountability.
- Đo được mức độ user có sẵn sàng đưa bạn bè vào vòng lặp accountability hay không.
- Kiểm chứng rằng fail events + reactions + streak tạo được engagement.

## 3.2. Mục tiêu trung hạn

- Tăng retention D7 và D30 so với app todo thông thường.
- Tăng completion rate của các task có accountability.
- Tạo virality tự nhiên thông qua kết bạn, feed và reaction.
- Tạo doanh thu ban đầu từ rewarded ads.

## 3.3. Mục tiêu dài hạn

- Xây dựng social habit network theo nhóm nhỏ.
- Mở rộng sang squad challenges, accountability circles, score và premium plan.

---

# 4. Chỉ số thành công

## 4.1. KPI sản phẩm

Các KPI đầu tiên cần được theo dõi gồm:

- Activation rate sau onboarding
- Tỷ lệ user tạo task đầu tiên trong ngày đăng ký
- Tỷ lệ user gửi hoặc nhận friend request
- Tỷ lệ task completed on time
- Tỷ lệ task failed trên tổng task occurrence
- Tỷ lệ fail events có ít nhất 1 reaction
- Tỷ lệ user mở feed ít nhất 1 lần/ngày
- Tỷ lệ user có Main Streak >= 3 ngày
- Tỷ lệ streak broken events được revive
- Retention D1, D7, D30
- Số bạn bè trung bình trên mỗi active user

## 4.2. Target định hướng cho giai đoạn MVP

Các target này là định hướng nội bộ, không phải cam kết ra bên ngoài:

- Activation rate > 40%
- Tỷ lệ tạo task đầu tiên > 70% user hoàn tất onboarding
- Tỷ lệ social fail events có reaction > 30%
- Feed open rate > 35% MAU
- D7 retention > 25%
- Tỷ lệ user dùng revive trên tổng lần mất streak > 15%

---

# 5. Stakeholders

## 5.1. Stakeholder nội bộ

Product Owner là người định hướng phạm vi MVP và quyết định product trade-offs.

Business Analyst chịu trách nhiệm tài liệu nghiệp vụ, luồng, rule, acceptance criteria và phối hợp giữa Product, UX, Engineering, QA.

UX/UI Designer chịu trách nhiệm wireframe, interaction design, notification flows, feed cards, empty states, error states và privacy affordance.

Mobile team Flutter chịu trách nhiệm app iOS/Android, notification handling, deep link, local state, auth flows, feed, task flows, ad integration.

Backend team Spring Boot chịu trách nhiệm business logic, scheduling, fail engine, feed fan-out, auth, API, moderation, push delivery, streak logic, audit logs.

QA chịu trách nhiệm test plan, test cases, regression, edge cases và UAT support.

Data/Analytics chịu trách nhiệm event taxonomy, dashboard, KPI tracking.

## 5.2. Stakeholder bên ngoài

Người dùng cuối là cá nhân có nhu cầu kỷ luật bản thân và/hoặc accountability với bạn bè.

App distribution stakeholders gồm App Store và Google Play vì sản phẩm cần dùng notification, account management, ad reward flows và có thể có user-generated content.

---

# 6. Phạm vi nghiệp vụ

## 6.1. In scope cho MVP

MVP bao gồm:

- Đăng ký/đăng nhập bằng email
- Xác minh email
- Quên mật khẩu / đặt lại mật khẩu
- Hồ sơ cá nhân cơ bản
- Kết bạn hai chiều
- Chặn, tắt tiếng, hủy kết bạn
- Tạo task one-time và recurring
- Reminders cơ bản
- Task fail engine
- Publish failure events
- Notification tới bạn bè
- Quick reaction preset
- Feed hiển thị fail events
- Comments đơn giản
- Main Streak
- Rewarded ads để revive streak
- Privacy settings cơ bản
- Sensitive task mode cơ bản
- Moderation/report cơ bản
- Analytics event tracking cơ bản

## 6.2. Out of scope cho MVP

Không thuộc phạm vi MVP:

- Đăng nhập social như Google, Apple, Facebook
- Chat 1-1 hoặc group chat
- Public global feed
- Nhóm cộng đồng lớn hoặc forum
- Collaboration task/team project management
- Calendar sync
- AI coach / smart planning
- Subscription/premium billing
- Leaderboards công khai
- Voice input / voice assistant
- Deep offline completion sync phức tạp

---

# 7. Người dùng mục tiêu

## 7.1. Primary persona

Người dùng cá nhân muốn hình thành thói quen và giữ kỷ luật nhưng dễ trì hoãn khi chỉ cam kết với chính mình.

## 7.2. Secondary persona

Người dùng muốn đưa bạn bè thân thiết vào cơ chế accountability để tạo động lực hoặc áp lực vừa phải.

## 7.3. Supporting persona

Bạn bè đóng vai trò tương tác nhanh, thả react, động viên hoặc quan sát tiến độ của bạn.

---

# 8. Giá trị kinh doanh và giá trị người dùng

## 8.1. Giá trị cho người dùng

- Có áp lực xã hội nhẹ để hoàn thành task.
- Có động lực duy trì streak.
- Có phản hồi nhanh từ bạn bè khi fail.
- Có cảm giác “mình đang được theo dõi tích cực”, tăng xác suất quay lại app.

## 8.2. Giá trị cho business

- Tăng retention nhờ social loop.
- Tăng DAU nhờ feed và notification.
- Tăng virality nhờ kết bạn.
- Tạo doanh thu từ rewarded ads mà không làm lệch core use case.

---

# 9. Business Requirements cấp cao

Các requirement dưới đây là yêu cầu nghiệp vụ nền tảng để sản phẩm giải bài toán đặt ra.

## BR-01

Hệ thống phải cho phép người dùng đăng ký và đăng nhập bằng email/password.

## BR-02

Hệ thống phải cho phép người dùng tạo task một lần và task lặp lại.

## BR-03

Hệ thống phải hỗ trợ cơ chế accountability ở mức từng task.

## BR-04

Người dùng phải có khả năng chọn bạn bè cụ thể để nhận thông báo khi task thất bại.

## BR-05

Khi một task occurrence không được hoàn thành trước hạn và hết grace period, hệ thống phải xác định đó là fail bằng server time.

## BR-06

Khi fail xảy ra, hệ thống phải tạo một Failure Event độc lập, lưu lịch sử và có thể hiển thị trong feed.

## BR-07

Failure Event phải có thể được notify tới nhóm bạn bè phù hợp.

## BR-08

Bạn bè phải có khả năng thả reaction nhanh từ notification hoặc trong ứng dụng.

## BR-09

Ứng dụng phải có feed để hiển thị các social events liên quan tới failure, late completion và streak milestones.

## BR-10

Ứng dụng phải có cơ chế streak để tăng retention và động lực dài hạn.

## BR-11

Ứng dụng phải cho phép revive streak bằng rewarded ads trong giới hạn hữu hạn.

## BR-12

Revive streak không được xóa lịch sử fail hoặc thu hồi phản ứng xã hội đã phát sinh.

## BR-13

Hệ thống phải cho phép người dùng kiểm soát quyền riêng tư, bao gồm task nhạy cảm, giới hạn hiển thị title task và quản lý bạn bè.

## BR-14

Hệ thống phải có cơ chế an toàn xã hội như block, mute, report và moderation cơ bản.

## BR-15

Hệ thống phải ghi nhận analytics để đo lường activation, retention, engagement, fail-to-react ratio và revive usage.

---

# 10. Giả định, phụ thuộc và ràng buộc

## 10.1. Giả định

- Người dùng chấp nhận email verification để dùng tính năng social.
- Người dùng sẵn sàng bật push notifications nếu muốn trải nghiệm accountability đầy đủ.
- Rewarded ad inventory đủ để support revive flow.
- User-generated content ở phạm vi MVP chủ yếu là tên task, comment ngắn, avatar và reactions.

## 10.2. Phụ thuộc

- Dịch vụ gửi email transactional cho verify/reset password
- Push notification infrastructure
- Rewarded ad provider
- Object storage cho avatar/proof media
- Analytics pipeline hoặc event collector
- App release process trên iOS/Android

## 10.3. Ràng buộc

- Ứng dụng mobile được triển khai bằng Flutter cross-platform
- Backend bằng Spring Boot
- Authentication giai đoạn đầu chỉ qua email/password
- Server time là nguồn sự thật cho fail evaluation
- MVP chưa tối ưu cho offline-first phức tạp

---

# 11. Rủi ro và hướng giảm thiểu

## 11.1. Rủi ro social pressure quá mạnh

Người dùng có thể cảm thấy xấu hổ hoặc không thoải mái nếu app quá “toxic”.

Giảm thiểu:

- default là Selected Friends, không phải public
- default reaction là supportive
- playful reactions chỉ opt-in
- có mute, block, report
- có sensitive task alias

## 11.2. Rủi ro user lách luật

Người dùng có thể cố đổi deadline sát giờ hoặc sửa task sau khi fail.

Giảm thiểu:

- lock window cho accountable tasks
- immutable failure event
- audit log cho edit quan trọng
- server-authoritative fail timing

## 11.3. Rủi ro notification fatigue

Bạn bè có thể bị spam nếu người dùng fail quá nhiều.

Giảm thiểu:

- quiet hours
- mute user
- limit kiểu summary cho một số trường hợp
- giữ audience ở Selected Friends

## 11.4. Rủi ro gian lận rewarded ads

Người dùng hoặc client có thể cố tạo revive trái phép.

Giảm thiểu:

- server-side verification
- idempotency key
- revive limits
- audit logs

## 11.5. Rủi ro privacy

Một số task mang tính cá nhân, sức khỏe, tinh thần hoặc công việc nhạy cảm.

Giảm thiểu:

- sensitive mode
- alias cho social display
- generic lock screen content
- visibility settings chi tiết

---

# 12. Release Strategy

## 12.1. MVP

Mục tiêu MVP là chứng minh:

- user có sẵn sàng thêm bạn bè vào vòng accountability hay không,
- social failure notification có tạo engagement không,
- streak + revive có tăng retention không.

## 12.2. Phase 2

Tập trung tăng chiều sâu retention:

- proof of completion
- streak freeze
- comeback missions
- circles / close friends
- success share có kiểm soát
- feed ranking nhẹ

## 12.3. Phase 3

Mở rộng chiều rộng hệ sinh thái:

- group challenges
- accountability score
- premium plan
- calendar integrations
- AI-assisted nudges

---

# 13. Business Acceptance Criteria

MVP được coi là đạt yêu cầu business khi thỏa các điều kiện sau:

1. Người dùng có thể đi hết một vòng lặp hoàn chỉnh từ đăng ký → tạo task → fail task → bạn bè nhận notify → bạn bè react → user thấy fail trên feed.
2. Hệ thống có thể tính Main Streak, làm mất streak khi fail và phục hồi streak qua rewarded ad trong giới hạn cho phép.
3. Lịch sử fail vẫn được giữ nguyên ngay cả khi streak được revive.
4. Social interactions không vượt khỏi visibility và privacy settings của user.
5. Có đủ logging và analytics để đo activation, engagement, retention và revive conversion.
6. Có đủ safety controls để block, mute, report và xử lý moderation cơ bản.

---

# 14. Sign-off

Prepared by: BA / Product
Reviewed by: Product Owner / Engineering Lead / Design Lead / QA Lead
Approved by: TBD

---

# PHẦN II – PRD (Product Requirements Document)

# 1. Product Overview

## 1.1. Product Vision

Xây dựng một ứng dụng task/habit mang tính social accountability, nơi việc không hoàn thành task không chỉ là một trạng thái nội bộ, mà trở thành một sự kiện xã hội trong phạm vi bạn bè được chọn. Mục tiêu là dùng phản hồi xã hội và streak để gia tăng kỷ luật hành vi, đồng thời tạo ra một loop quay lại ứng dụng hằng ngày.

## 1.2. Product Positioning

Đây không phải chỉ là một todo app. Đây là một **social accountability system**.

## 1.3. Value Proposition

Người dùng không chỉ ghi việc cần làm mà còn cam kết công khai trong phạm vi bạn bè của mình. Sự thất bại có “hậu quả xã hội” vừa đủ để tạo động lực, nhưng vẫn có cơ chế an toàn, riêng tư và cứu vãn.

---

# 2. Product Goals và Non-goals

## 2.1. Product Goals

- Tạo closed-loop giữa task, failure, feed, reaction và streak.
- Giữ trải nghiệm đơn giản đủ để user mới hiểu ngay.
- Đảm bảo lịch sử social trung thực, không bị rewrite.
- Thiết kế privacy đủ mạnh để social pressure không trở thành social harm.
- Tạo nền tảng kỹ thuật mở rộng được cho future hooks.

## 2.2. Non-goals

- Không xây thành project management tool cho team doanh nghiệp.
- Không mở public feed.
- Không ưu tiên features thiên về planning chuyên sâu như Gantt, dependency, workload management.
- Không cố hỗ trợ offline-first phức tạp ở giai đoạn đầu.
- Không nhồi quá nhiều hook/gamification vào MVP.

---

# 3. Personas và Jobs-to-be-Done

## 3.1. Persona A – Self Improver

Mục tiêu là duy trì kỷ luật. Người này thích todo/habit app nhưng hay bỏ ngang sau vài ngày. Họ cần một cơ chế khiến mình “khó lười” hơn.

**JTBD**: Khi tôi cam kết một việc quan trọng, tôi muốn có một hệ thống khiến tôi thấy ngại nếu fail, để tôi có thêm động lực hoàn thành.

## 3.2. Persona B – Accountability Seeker

Người này chủ động muốn bạn bè biết nếu mình fail. Họ chấp nhận social pressure trong nhóm nhỏ.

**JTBD**: Khi tôi đặt mục tiêu, tôi muốn một số bạn bè theo dõi kết quả để tôi nghiêm túc hơn với cam kết của mình.

## 3.3. Persona C – Supportive Friend

Người này không nhất thiết là power user tạo nhiều task, nhưng có xu hướng react nhanh và tương tác với feed.

**JTBD**: Khi bạn tôi fail, tôi muốn phản hồi ngay trong vài giây để động viên hoặc thể hiện rằng tôi đang theo dõi.

---

# 4. Product Principles

## 4.1. History must be honest

Một failure event đã publish thì không được biến mất một cách âm thầm.

## 4.2. Social pressure must be bounded

Pressure phải ở phạm vi bạn bè được chọn, có quyền riêng tư, có mute/block và không biến thành bullying.

## 4.3. Streak must have integrity

Revive chỉ cứu streak, không xóa lịch sử fail.

## 4.4. Simplicity over feature bloat

MVP phải giải quyết một loop thật chắc thay vì trải rộng quá nhiều tính năng.

## 4.5. Mobile-first interaction

Notification, quick reaction, feed cards và deep links là trung tâm của trải nghiệm.

---

# 5. Core Product Loop

## 5.1. Primary loop

User tạo task có accountability.
Task đến hạn.
User hoàn thành hoặc fail.
Nếu fail, bạn bè nhận notification.
Bạn bè react.
Event hiển thị trên feed.
User thấy social feedback.
User tiếp tục tạo task mới hoặc cố gắng giữ streak.

## 5.2. Retention loop

Task → Fail/Complete → Social feedback → Feed revisit → Streak awareness → New commitment

## 5.3. Monetization loop

Fail breaks streak → User được mời revive → User xem rewarded ad → Streak restored → User tiếp tục loop

---

# 6. Information Architecture

App gồm các khu vực chính sau:

- Auth
- Onboarding
- Home / My Tasks
- Task Create / Edit / Detail
- Feed
- Event Detail
- Friends
- Friend Requests
- Notifications Center
- Streak Center
- Profile
- Settings

---

# 7. Functional Requirements

# 7.1. Module A – Authentication & Account

## Mục tiêu

Cho phép người dùng tạo tài khoản, xác thực email, đăng nhập và quản lý phiên an toàn.

## User stories

**US-A1**: Là một người dùng mới, tôi muốn đăng ký bằng email để bắt đầu sử dụng ứng dụng.
**US-A2**: Là một người dùng, tôi muốn xác minh email để mở khóa social features.
**US-A3**: Là một người dùng quên mật khẩu, tôi muốn reset mật khẩu qua email.
**US-A4**: Là một người dùng, tôi muốn đổi mật khẩu và quản lý phiên đăng nhập.

## Functional requirements

**FR-A1** Ứng dụng phải hỗ trợ đăng ký bằng email/password.
**FR-A2** Ứng dụng phải validate email unique.
**FR-A3** Ứng dụng phải validate username unique.
**FR-A4** Password phải có chính sách độ mạnh tối thiểu.
**FR-A5** Sau khi đăng ký, hệ thống phải gửi email verify.
**FR-A6** User chưa verify email vẫn có thể đăng nhập và dùng task private cơ bản.
**FR-A7** User chưa verify email không được dùng social features.
**FR-A8** Ứng dụng phải hỗ trợ forgot password và reset password bằng token có thời hạn.
**FR-A9** Ứng dụng phải hỗ trợ access token + refresh token.
**FR-A10** Ứng dụng phải hỗ trợ logout thiết bị hiện tại và logout all devices.

## Acceptance criteria

1. Khi người dùng đăng ký bằng email hợp lệ, password hợp lệ và username chưa tồn tại, hệ thống tạo account thành công ở trạng thái chưa verify.
2. Sau khi đăng ký thành công, email verify được gửi.
3. Nếu email đã tồn tại, hệ thống trả lỗi rõ ràng và không tạo account mới.
4. Nếu user chưa verify email, user không thể gửi friend request, react hoặc comment.
5. Khi user yêu cầu reset password, token reset phải có thời hạn và chỉ dùng một lần.
6. Khi refresh token hết hạn hoặc bị thu hồi, user phải đăng nhập lại.

---

# 7.2. Module B – Onboarding

## Mục tiêu

Đưa user từ trạng thái “vừa tạo account” sang “hiểu cơ chế sản phẩm và hoàn thành hành động đầu tiên”.

## User stories

**US-B1**: Là user mới, tôi muốn hiểu app này khác todo app bình thường ở điểm nào.
**US-B2**: Tôi muốn tạo task đầu tiên ngay trong onboarding.
**US-B3**: Tôi muốn được nhắc bật notifications vì đó là phần quan trọng của app.

## Functional requirements

**FR-B1** Onboarding phải giải thích ngắn gọn về accountability, social fail notifications và streak.
**FR-B2** Onboarding phải thu thập timezone.
**FR-B3** Onboarding phải xin quyền notifications ở thời điểm phù hợp.
**FR-B4** Onboarding nên cho user chọn style mặc định: private hoặc selected friends.
**FR-B5** Onboarding nên thúc đẩy tạo task đầu tiên.
**FR-B6** Onboarding có thể gợi ý mời bạn bè sau khi task đầu tiên được tạo.

## Acceptance criteria

1. User có thể hoàn tất onboarding mà không cần thêm bạn bè ngay.
2. Sau onboarding, user phải có khả năng đi thẳng tới màn tạo task đầu tiên.
3. Nếu user từ chối notification permission, app vẫn dùng được nhưng phải hiển thị trạng thái hạn chế trải nghiệm.

---

# 7.3. Module C – Friend Graph

## Mục tiêu

Tạo lớp social tối giản, an toàn và đủ để accountability hoạt động.

## User stories

**US-C1**: Tôi muốn tìm bạn bằng username.
**US-C2**: Tôi muốn gửi và nhận friend request.
**US-C3**: Tôi muốn block hoặc mute nếu không muốn tương tác nữa.

## Functional requirements

**FR-C1** Hệ thống phải hỗ trợ friend request hai chiều.
**FR-C2** Hệ thống phải hỗ trợ trạng thái none, request_sent, request_received, friends, blocked, muted.
**FR-C3** Hệ thống phải cho phép tìm user bằng username.
**FR-C4** Tùy privacy, hệ thống có thể cho phép tìm bằng email.
**FR-C5** Chỉ mutual friends mới được chọn vào accountability audience.
**FR-C6** User phải có thể unfriend, mute và block.
**FR-C7** Block phải chặn tất cả social visibility hai chiều.

## Acceptance criteria

1. Khi A gửi friend request cho B, B thấy request ở màn incoming requests.
2. Khi B accept, A và B trở thành friends và có thể được chọn vào selected audience.
3. Nếu A block B, hai bên không thấy feed item của nhau và không thể tương tác.
4. Nếu A mute B, A không nhận push từ B nhưng vẫn có thể thấy feed nếu chưa block.

---

# 7.4. Module D – Task Management

## Mục tiêu

Cho phép người dùng tạo và quản lý task/habit phục vụ cả planning lẫn accountability.

## User stories

**US-D1**: Tôi muốn tạo task một lần hoặc lặp lại.
**US-D2**: Tôi muốn chọn deadline, reminder, grace period và audience cho task.
**US-D3**: Tôi muốn chỉnh sửa task nhưng không thể gian lận hệ thống.

## Functional requirements

**FR-D1** User phải tạo được one-time task.
**FR-D2** User phải tạo được recurring task theo ngày, tuần hoặc custom recurrence.
**FR-D3** Task phải có tối thiểu title và due time/date.
**FR-D4** Task có thể có description, category, checklist, reminder, grace period, social alias, sensitive flag.
**FR-D5** Task có thể bật hoặc tắt accountability.
**FR-D6** Task có thể chọn visibility là Private, Selected Friends hoặc All Friends.
**FR-D7** Task có thể đánh dấu count toward streak.
**FR-D8** Hệ thống phải generate Task Occurrence cho recurring tasks.
**FR-D9** User phải có thể complete occurrence đúng hạn.
**FR-D10** User phải có thể complete occurrence muộn sau khi fail.
**FR-D11** Accountable task phải bị áp dụng lock window trước deadline.
**FR-D12** Xóa task template không được xóa historical occurrences và events đã publish.

## Acceptance criteria

1. Khi user tạo recurring task, hệ thống phải tạo occurrences cho một cửa sổ thời gian cấu hình trước.
2. Khi task bật accountability, user chỉ được chọn audience là bạn bè hợp lệ.
3. Khi đã vào lock window, user không được đổi due time hoặc audience để tránh lách fail.
4. Nếu occurrence đã fail, user vẫn có thể complete late nhưng event fail không bị xóa.
5. Khi task template bị xóa, lịch sử occurrence và feed events cũ vẫn còn.

---

# 7.5. Module E – Failure Engine

## Mục tiêu

Đây là core engine của sản phẩm, quyết định khi nào một task bị coi là fail và cách hệ thống phát sinh social consequences.

## User stories

**US-E1**: Tôi muốn hệ thống tính fail công bằng và nhất quán.
**US-E2**: Tôi muốn social event phản ánh đúng những gì đã xảy ra.
**US-E3**: Tôi không muốn có khả năng “sửa lịch sử” sau khi fail.

## Functional requirements

**FR-E1** Occurrence bị fail khi current server time > due_at + grace_period và trạng thái chưa hoàn thành đúng hạn.
**FR-E2** Khi fail, occurrence đổi status sang FAILED.
**FR-E3** Khi fail, hệ thống tạo Failure Event độc lập.
**FR-E4** Failure Event phải snapshot title, alias, due time, audience, visibility, reaction mode, streak before và streak after.
**FR-E5** Failure Event phải immutable về lịch sử; chỉ được bổ sung trạng thái như late completed hoặc revived.
**FR-E6** Nếu user hoàn thành sau khi fail, occurrence được đánh dấu COMPLETED_LATE và event được gắn badge tương ứng.
**FR-E7** Server time là source of truth.
**FR-E8** Failure evaluation phải chạy tin cậy bằng scheduler hoặc job queue.

## Acceptance criteria

1. Khi một occurrence hết hạn và hết grace period, hệ thống phải tự động đánh fail mà không cần client online.
2. Failure Event được tạo đúng một lần cho mỗi occurrence fail.
3. Nếu cùng event được xử lý lặp lại do retry job, hệ thống phải idempotent.
4. Khi user complete late, event cũ được cập nhật, không tạo social post mới trừ khi business quyết định khác ở phase sau.

---

# 7.6. Module F – Notification System

## Mục tiêu

Biến fail event thành một tương tác tức thời và có tỷ lệ phản hồi cao.

## User stories

**US-F1**: Tôi muốn được nhắc trước deadline.
**US-F2**: Tôi muốn biết khi bạn mình fail.
**US-F3**: Tôi muốn thả react ngay từ notification mà không phải mở app.

## Functional requirements

**FR-F1** Hệ thống phải có push cho task reminders.
**FR-F2** Hệ thống phải có push cho friend failed task.
**FR-F3** Push fail notification phải hỗ trợ quick actions preset.
**FR-F4** Hệ thống phải có in-app notification center.
**FR-F5** Hệ thống phải log delivery status.
**FR-F6** Hệ thống phải tôn trọng quiet hours của người nhận.
**FR-F7** Sensitive task không được lộ title thật trên lock screen nếu user tắt setting hiển thị đầy đủ.

## Acceptance criteria

1. Khi fail event được tạo, audience hợp lệ phải nhận được push trong khoảng thời gian mục tiêu đã định.
2. Quick reaction từ notification phải được xử lý idempotent.
3. Nếu người nhận đang trong quiet hours, app phải trì hoãn hoặc giảm độ ưu tiên theo policy.
4. Nếu task là sensitive, notification lock screen chỉ hiển thị text generic hoặc alias.

---

# 7.7. Module G – Feed / News Feed

## Mục tiêu

Tạo timeline của accountability events để tăng revisit và engagement.

## User stories

**US-G1**: Tôi muốn xem các fail events của bạn bè mình.
**US-G2**: Tôi muốn xem ai đã react vào fail event của tôi.
**US-G3**: Tôi muốn bình luận ngắn để hỗ trợ hoặc tương tác.

## Functional requirements

**FR-G1** Feed phải có ít nhất tab Friends và tab Mine.
**FR-G2** Feed phải hiển thị fail events theo thứ tự thời gian giảm dần ở MVP.
**FR-G3** Feed item phải hiển thị avatar, display name, text event, title/alias task, time fail, reaction summary và comment count.
**FR-G4** User phải có thể react và comment từ event detail.
**FR-G5** User phải có thể report event hoặc comment.
**FR-G6** Feed phải tôn trọng block/mute/visibility rules.
**FR-G7** Event history phải được giữ lại để user xem lại.

## Acceptance criteria

1. User chỉ thấy feed items mà mình có quyền xem.
2. Nếu owner block viewer hoặc viewer block owner, item không được hiển thị.
3. Comment bị report hoặc bị moderation xóa phải không còn hiển thị công khai nhưng vẫn còn audit log nội bộ.

---

# 7.8. Module H – Streak & Gamification

## Mục tiêu

Tăng động lực và retention bằng một streak system rõ ràng, dễ hiểu, công bằng.

## User stories

**US-H1**: Tôi muốn biết mình đang có streak bao nhiêu ngày.
**US-H2**: Tôi muốn hiểu vì sao streak của mình tăng hoặc giảm.
**US-H3**: Tôi muốn milestone tạo cảm giác tiến bộ.

## Functional requirements

**FR-H1** App phải có Main Streak cấp toàn ứng dụng.
**FR-H2** Mỗi ngày có thể có trạng thái streak là PENDING, PASSED, FAILED, REVIVED hoặc NEUTRAL.
**FR-H3** Một ngày được PASSED khi toàn bộ streak-eligible occurrences đến hạn trong ngày được hoàn thành đúng hạn.
**FR-H4** Một ngày là FAILED khi có ít nhất một eligible occurrence fail mà không được revive/freeze cứu.
**FR-H5** Late completion không tự động chuyển FAILED thành PASSED.
**FR-H6** App phải hiển thị milestone streak.
**FR-H7** Có thể hỗ trợ task-specific streak ở level phụ nhưng Main Streak là trọng tâm ở MVP.

## Acceptance criteria

1. Nếu trong ngày không có eligible occurrences nào, ngày đó là NEUTRAL và không làm đứt streak.
2. Nếu có một occurrence fail không được revive, Main Streak bị break.
3. Nếu event gây break streak được revive hợp lệ, Main Streak được phục hồi nhưng event fail vẫn giữ nguyên.
4. UI phải hiển thị current streak và today status tách biệt.

---

# 7.9. Module I – Rewarded Ads & Streak Revive

## Mục tiêu

Tạo cơ chế cứu streak có kiểm soát để vừa tăng retention vừa tạo doanh thu.

## User stories

**US-I1**: Tôi muốn có một cơ hội hữu hạn để cứu streak khi lỡ fail.
**US-I2**: Tôi muốn hiểu rõ revive chỉ cứu streak chứ không xóa fail.
**US-I3**: Tôi muốn hệ thống xử lý revive công bằng và không bị lỗi.

## Functional requirements

**FR-I1** User chỉ revive được khi event gây break streak còn trong revive window.
**FR-I2** Revive window mặc định là 24 giờ sau fail.
**FR-I3** Revive phải bị giới hạn theo policy sản phẩm.
**FR-I4** Revive chỉ được xác nhận sau khi ad reward được xác thực ở server.
**FR-I5** Revive phải idempotent.
**FR-I6** Revive thành công phải gắn cờ vào event và update streak ledger.
**FR-I7** Revive không được xóa Failure Event, reaction hoặc comment.

## Acceptance criteria

1. Nếu user chưa đủ điều kiện revive, app phải thông báo rõ lý do.
2. Nếu ad callback không hợp lệ, revive không được cấp.
3. Nếu ad callback bị gửi trùng, hệ thống không được revive nhiều lần.
4. Sau revive thành công, Main Streak được khôi phục về giá trị logic tương ứng trước khi bị break.

---

# 7.10. Module J – Settings, Privacy & Safety

## Mục tiêu

Bảo đảm người dùng có quyền kiểm soát visibility, discoverability và mức độ social pressure.

## User stories

**US-J1**: Tôi muốn chọn ai thấy failure của mình.
**US-J2**: Tôi muốn ẩn title task nhạy cảm.
**US-J3**: Tôi muốn tắt tiếng hoặc chặn người khác nếu thấy không thoải mái.

## Functional requirements

**FR-J1** User phải có discoverability settings.
**FR-J2** User phải có default social visibility settings cho task mới.
**FR-J3** User phải có setting cho hiển thị title task trên lock screen.
**FR-J4** User phải có quiet hours.
**FR-J5** User phải có mute, block và report.
**FR-J6** User phải có thể đánh dấu task là sensitive và đặt social alias.

## Acceptance criteria

1. Khi user bật sensitive mode, title thật không được lộ trên lock screen nếu chưa cho phép.
2. Khi user block ai đó, toàn bộ tương tác social hai chiều bị ngắt.
3. Khi user mute ai đó, feed có thể vẫn còn nhưng push bị tắt theo preference.

---

# 7.11. Module K – Admin, Moderation & Ops

## Mục tiêu

Cung cấp bộ công cụ vận hành tối thiểu để xử lý abuse, support và theo dõi hệ thống.

## Functional requirements

**FR-K1** Admin phải tra cứu được user, event và report.
**FR-K2** Admin phải xem được history reports và action logs.
**FR-K3** Admin phải soft-delete comment hoặc ẩn event khỏi view công khai khi cần.
**FR-K4** Admin phải có feature flags cơ bản cho reaction mode, revive policy hoặc rollout.
**FR-K5** Hệ thống phải có dashboard tối thiểu cho DAU, fail events, reactions, revive usage và push delivery rate.

---

# 8. Business Logic chi tiết

# 8.1. Task Lifecycle

Trạng thái gợi ý của một Task Occurrence:

```text
SCHEDULED -> ACTIVE -> COMPLETED_ON_TIME
SCHEDULED -> ACTIVE -> FAILED -> COMPLETED_LATE
SCHEDULED -> ACTIVE -> CANCELLED
COMPLETED_ON_TIME / COMPLETED_LATE / FAILED -> ARCHIVED (history view)
```

Giải thích:

- `SCHEDULED`: occurrence đã được sinh ra nhưng chưa vào thời điểm thực thi.
- `ACTIVE`: occurrence đã bắt đầu tồn tại trong ngày/khung thời gian và đang chờ hoàn thành.
- `COMPLETED_ON_TIME`: user hoàn thành trước due time + grace period.
- `FAILED`: quá hạn và không hoàn thành.
- `COMPLETED_LATE`: user hoàn thành sau khi đã fail.
- `CANCELLED`: chỉ cho phép trong các rule nhất định, không dùng để lách fail.
- `ARCHIVED`: trạng thái hiển thị lịch sử.

---

# 8.2. Failure Logic

Một occurrence bị fail khi:

- current server time > due_at + grace_period
- occurrence chưa ở trạng thái `COMPLETED_ON_TIME`

Khi fail xảy ra:

1. occurrence chuyển sang `FAILED`
2. Failure Event được tạo
3. streak ledger được cập nhật
4. feed items được fan-out tới audience
5. push notifications được gửi
6. revive eligibility được tính

---

# 8.3. Snapshot Logic

Failure Event phải lưu snapshot tại thời điểm fail:

- title hoặc alias đã dùng
- due time
- failed time
- audience
- visibility
- reaction mode
- streak before / after
- timezone snapshot nếu cần

Mục đích là bảo đảm lịch sử không bị thay đổi nếu user chỉnh sửa task hoặc thay đổi setting về sau.

---

# 8.4. Edit & Lock Rules

Để tránh người dùng lách accountability:

- accountable task có lock window mặc định 60 phút trước deadline
- trong lock window, user có thể sửa title/description nhưng không được đổi due time hoặc audience
- task đã fail không được sửa theo cách làm biến mất event fail
- xóa task template không xóa event lịch sử

---

# 8.5. Late Completion Logic

Nếu user hoàn thành task sau khi fail:

- occurrence đổi thành `COMPLETED_LATE`
- event fail gốc vẫn giữ
- event được bổ sung trạng thái “đã hoàn thành muộn”
- streak không tự động quay lại trừ khi có revive hợp lệ

---

# 8.6. Main Streak Logic

Mỗi ngày trong timezone của user được tính như sau:

- `NEUTRAL`: không có streak-eligible occurrences đến hạn trong ngày
- `PASSED`: tất cả streak-eligible occurrences của ngày đó hoàn thành đúng hạn
- `FAILED`: có ít nhất 1 eligible occurrence fail mà không được revive/freeze cứu
- `REVIVED`: ngày từng fail nhưng được cứu bởi revive hợp lệ
- `PENDING`: ngày hiện tại chưa thể kết luận vì vẫn còn occurrence chưa tới hạn

Main Streak là số ngày liên tiếp gần nhất ở trạng thái PASSED hoặc REVIVED, tính lùi từ ngày gần nhất đã finalized.

---

# 8.7. Revive Logic

Điều kiện revive:

- event gây break streak
- event còn trong revive window
- chưa revive trước đó
- chưa vượt daily/monthly revive limit
- ad verification hợp lệ

Hệ quả revive:

- Main Streak được phục hồi
- event fail vẫn tồn tại
- event được đánh dấu `streak_revived = true`
- reaction/comment không mất
- notification cũ không bị thu hồi

---

# 8.8. Visibility Matrix

## Private

Chỉ owner thấy occurrence và event. Không có social fan-out.

## Selected Friends

Chỉ các mutual friends được chọn trước đó mới thấy event và nhận notify.

## All Friends

Tất cả mutual friends hiện tại được thấy event, trừ người bị block.

## Muted

Muting ảnh hưởng kênh nhận push/in-app alert, không nhất thiết xóa hoàn toàn feed visibility nếu policy chưa block.

## Blocked

Không có visibility, không có reaction, không có comments, không có friend interaction.

---

# 8.9. Reaction Logic

- Mỗi user chỉ có 1 active reaction trên 1 event
- Reaction mới thay reaction cũ
- Reaction có thể được gửi từ notification hoặc trong app
- Reaction từ notification phải là preset, không phải free text
- Playful reactions chỉ bật khi owner opt-in hoặc feature flag cho phép

Preset reaction cho MVP:

- 💪 Cố lên
- ❤️ Đồng cảm
- 👀 Theo dõi

---

# 9. Notification Catalog

## 9.1. Types

- verify email
- reset password
- task reminder
- friend request received
- friend request accepted
- friend failed a task
- someone reacted to your event
- someone commented on your event
- streak milestone
- streak broken
- streak revive available
- weekly recap

## 9.2. Failure notification rules

Failure notification phải:

- tôn trọng visibility
- tôn trọng block/mute
- tôn trọng quiet hours
- dùng generic text cho sensitive tasks nếu cần
- chứa deep link tới event detail

## 9.3. Sample copy

Non-sensitive:
“Minh vừa fail ‘Gym 6AM’. Thả react?”

Sensitive:
“Minh vừa fail một task cá nhân. Thả react?”

---

# 10. Screen List

## 10.1. Authentication

- Splash
- Login
- Register
- Verify Email
- Forgot Password
- Reset Password

## 10.2. Main App

- Home / My Tasks
- Create Task
- Edit Task
- Task Detail
- Feed
- Event Detail
- Friends
- Friend Requests
- Search Users
- Notifications Center
- Streak Center
- Profile
- Settings

## 10.3. Optional Ops

- Admin moderation dashboard
- Analytics dashboard

---

# 11. Data Model Summary

## 11.1. Core entities

- User
- UserProfile
- FriendRequest
- Friendship
- UserBlock
- UserMutePreference
- TaskTemplate
- TaskSubtask
- TaskOccurrence
- TaskProof
- AccountabilityEvent
- EventReaction
- EventComment
- FeedItem
- StreakLedger
- RewardedAdRevive
- DeviceToken
- NotificationLog
- AbuseReport
- AuditLog

## 11.2. Data principles

- Failure Event là object lịch sử riêng
- Feed item có thể là layer phân phối của event
- Streak nên có ledger thay vì chỉ lưu một con số current streak
- Ad revive cần lưu session và verification state
- Action nhạy cảm phải có audit log

---

# 12. API Scope Outline

MVP có thể dùng REST API. Realtime có thể xử lý bằng polling nhẹ hoặc socket cho các điểm cần thiết sau này.

## Auth

- register
- verify email
- resend verification
- login
- refresh
- forgot password
- reset password
- logout

## Profile

- get me
- update profile
- update privacy
- update notification preferences

## Social

- search users
- send friend request
- list incoming/outgoing requests
- accept/decline request
- unfriend
- mute
- block

## Tasks

- create task
- list tasks
- get task detail
- update task
- delete task
- list occurrences
- complete occurrence
- complete late occurrence
- upload proof

## Feed & Events

- get feed
- get event detail
- react event
- remove or replace reaction
- list comments
- create comment
- report event/comment

## Streak

- get current streak
- get streak history
- get revive eligibility
- start revive
- confirm revive

## Notifications

- register device token
- get notifications
- mark read
- read all

---

# 13. Technical Direction

## 13.1. Mobile

Flutter cross-platform. Cấu trúc theo feature modules. State management nên dùng Riverpod hoặc BLoC. Deep linking cần support event detail, task detail và friend request.

## 13.2. Backend

Spring Boot theo mô hình modular monolith để giữ tốc độ phát triển và transaction logic rõ ràng ở giai đoạn đầu.

Các domain module chính:

- Auth
- User/Profile
- Friend
- Task
- Occurrence Scheduling
- Failure/Event
- Feed
- Notifications
- Streak
- Rewarded Ad Revive
- Moderation
- Analytics

## 13.3. Storage & background processing

- Relational database cho transactional data
- Cache/short-lived state cho token, rate limit, job hỗ trợ
- Object storage cho avatar/proof
- Scheduler hoặc job worker để evaluate fail events
- Push worker để fan-out notification và log delivery

## 13.4. Security

- Password hashing mạnh
- Access token ngắn hạn + refresh token rotation
- Rate limit cho login, resend verification, friend requests, revive flow
- Ownership validation ở toàn bộ endpoint
- Audit log cho edit deadline, revive, block, moderation actions

---

# 14. Non-Functional Requirements

## 14.1. Performance

- Common API p95 dưới ngưỡng mục tiêu nội bộ
- Feed first load đủ nhanh để không phá trải nghiệm revisit
- Failure notification nên được dispatch trong vòng dưới 60 giây kể từ lúc fail event sinh ra

## 14.2. Reliability

- Core APIs phải đủ ổn định cho daily use
- Scheduler và push jobs phải có retry
- Event creation và streak updates phải idempotent

## 14.3. Scalability

- Thiết kế phải cho phép tăng số lượng feed fan-out theo audience size mà không phải rewrite toàn bộ kiến trúc quá sớm

## 14.4. Privacy

- Mask title task nhạy cảm
- Discoverability controls
- Data delete / account delete
- Block, mute, report

## 14.5. Accessibility

- font scaling
- dark mode
- accessible labels cho actions
- không dựa hoàn toàn vào màu sắc để biểu diễn status

## 14.6. Localization

- timezone-aware scheduling
- date/time format theo locale
- dễ mở rộng i18n

---

# 15. Analytics & Tracking

## 15.1. Event taxonomy

- sign_up_completed
- email_verified
- onboarding_completed
- task_created
- task_completed_on_time
- task_failed
- fail_event_published
- fail_notification_sent
- fail_notification_opened
- fail_reaction_added
- event_commented
- feed_opened
- streak_broken
- streak_revive_started
- streak_revive_success
- streak_milestone_reached
- friend_request_sent
- friend_request_accepted

## 15.2. Dashboard tối thiểu

- DAU / WAU / MAU
- activation funnel
- task creation volume
- on-time completion rate
- fail event volume
- fail-to-react ratio
- feed engagement
- revive conversion
- D1 / D7 / D30 retention
- push delivery success rate

---

# 16. Edge Cases

## 16.1. User đổi timezone

Future occurrences theo timezone mới. Historical event giữ snapshot cũ để không sai logic streak và lịch sử.

## 16.2. User fail rồi xóa task

Task template có thể biến mất khỏi active list, nhưng occurrence và event lịch sử vẫn phải tồn tại.

## 16.3. User unfriend sau khi event đã publish

Event cũ đã phân phối có thể còn trong lịch sử người nhận tùy retention policy, nhưng future notifications/feed distribution không tiếp tục.

## 16.4. Mạng yếu khi user complete sát deadline

Ở MVP, hệ thống ưu tiên server-authoritative timestamp. Nếu server nhận request sau deadline, occurrence có thể fail. Cần truyền đạt rõ trong UX cho accountable tasks.

## 16.5. Ad callback trễ hoặc thất bại

UI hiển thị trạng thái pending verification. Chỉ commit revive sau khi server xác minh thành công.

## 16.6. Repeated push action

Reaction từ push phải idempotent và không được tạo duplicate reactions.

## 16.7. Block hoặc mute thay đổi giữa lúc event được tạo và lúc notification đang chuẩn bị gửi

Notification worker phải kiểm tra lại eligibility trước khi dispatch.

---

# 17. MVP Scope & Phased Roadmap

## 17.1. MVP – Must Have

- Email auth + verify + reset password
- Profile cơ bản
- Friend graph cơ bản
- One-time + recurring tasks
- Reminder cơ bản
- Failure engine
- Failure event + feed
- Quick reactions
- Comments đơn giản
- Main Streak
- Rewarded revive
- Privacy/sensitive mode cơ bản
- Mute/block/report
- Analytics cơ bản

## 17.2. Phase 2 – Should Have

- Proof of completion
- Streak freeze
- Comeback mission
- Close friends / circles
- Success sharing có giới hạn
- Better feed ranking
- Weekly recap tốt hơn

## 17.3. Phase 3 – Could Have

- Squad challenges
- Accountability score
- Premium plan
- Calendar sync
- AI-assisted nudges
- Richer social graph

---

# 18. UAT Scenarios trọng yếu

## UAT-01 – Signup & verification

User đăng ký thành công, nhận email verify, login được nhưng chưa dùng social features cho tới khi verify.

## UAT-02 – Friend request

User A gửi request cho user B, user B accept, hai bên trở thành friends.

## UAT-03 – Create accountable task

User tạo recurring task, chọn selected friends, set due time, grace period và reminders thành công.

## UAT-04 – Fail event publish

Occurrence quá hạn, backend đánh fail, tạo event, fan-out feed và gửi push tới audience.

## UAT-05 – Quick reaction

Friend bấm react từ notification, owner thấy reaction trong app, reaction count cập nhật đúng.

## UAT-06 – Complete late

Sau fail, owner complete task muộn, event hiển thị trạng thái completed late, nhưng fail history vẫn giữ.

## UAT-07 – Break streak and revive

Fail event làm streak đứt, user xem rewarded ad, server verify thành công, streak được revive nhưng event fail vẫn còn.

## UAT-08 – Sensitive task masking

Task sensitive khi fail chỉ hiển thị generic text trên lock screen và alias trong feed nếu cấu hình như vậy.

## UAT-09 – Block user

A block B, hai bên không còn thấy feed của nhau và không tương tác được.

## UAT-10 – Edit lock window

User không thể đổi due time hoặc audience trong lock window của accountable task.

---

# 19. Open Decisions đã khuyến nghị

Các quyết định dưới đây nên được xem là default cho MVP:

1. **Default audience = Selected Friends**
2. **Default reaction mode = Supportive**
3. **Failure Event là immutable history object**
4. **Revive không xóa fail**
5. **Grace period mặc định = 10 phút**
6. **Lock window mặc định = 60 phút**
7. **Revive window = 24 giờ**
8. **Revive limit = 1 lần/ngày, 3 lần/30 ngày**
9. **Feed MVP = chronological**
10. **Server time là source of truth**

---

# 20. Product Decision Log khuyến nghị giữ kèm tài liệu

Nên mở một mục decision log riêng trong Confluence/Notion để khóa các quyết định có ảnh hưởng lớn tới product integrity:

- private task có được tính vào Main Streak không
- all friends visibility có mở ngay trong MVP không
- success sharing có bật trong MVP hay để feature flag
- comments có cho phép trên mọi event types hay chỉ fail events
- playful reactions có release ngay hay để phase sau
- late completion có tạo secondary notification hay chỉ update event detail

Khuyến nghị hiện tại:

- private task vẫn có thể count toward streak nếu `countTowardStreak = true`
- all friends mode có thể tồn tại nhưng không để default
- success sharing để feature flag hoặc phase sau
- comments cho fail events ở MVP là đủ
- playful reactions để feature flag off
- late completion chỉ update event hiện tại, không tạo post mới

---

# 21. Kết luận

Sản phẩm này có điểm mạnh rõ ràng ở chỗ kết hợp được:

- lập kế hoạch cá nhân,
- áp lực xã hội trong phạm vi nhỏ,
- gamification có tính trung thực,
- monetization tự nhiên bằng rewarded revive.

Ba phần quan trọng nhất phải được thiết kế thật chắc ngay từ đầu là:

1. **Failure Engine**
2. **Social Notification + Reaction Flow**
3. **Streak Integrity + Revive Rules**

Nếu ba phần này rõ, phần còn lại như feed, comments, milestone và future hooks sẽ phát triển thuận hơn rất nhiều.
