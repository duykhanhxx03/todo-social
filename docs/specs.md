Dưới đây là bản **BA specs / functional specs** ở mức đủ sâu để team Product, UX, Flutter, Spring Boot và QA có thể bắt đầu breakdown.

Tôi sẽ dùng vài khái niệm cố định ngay từ đầu để tránh mâu thuẫn logic:

- **Task Template**: mẫu task, ví dụ “Đi gym lúc 6:00 mỗi ngày”.
- **Task Occurrence**: một lần thực thi cụ thể của task, ví dụ “Đi gym ngày 12/04”.
- **Failure Event**: sự kiện thất bại đã được publish ra social layer. Đây là object riêng, không phụ thuộc việc task sau đó có bị sửa hay xóa.
- **Main Streak**: streak chính của người dùng ở cấp ứng dụng.
- **Revive Streak**: khôi phục streak, **không xóa sự kiện fail**, không thu hồi notification đã gửi.

---

# 1) Tổng quan sản phẩm

## 1.1. Tên tạm

**Accountability Social Todo App**
Tên marketing có thể chọn sau, ví dụ: **CommitLoop**, **FailFeed**, **StreakBuddy**, **DoOrShow**.

## 1.2. Bài toán

Phần lớn app todo/habit hiện nay thất bại vì:

- người dùng tự hứa với chính mình nhưng không có hậu quả xã hội,
- reminder đơn thuần không đủ mạnh,
- thiếu cảm giác “bị nhìn thấy”,
- streak có nhưng chưa gắn với social pressure.

## 1.3. Giải pháp

Ứng dụng cho phép người dùng:

- tạo task/habit có deadline,
- chọn bạn bè chịu trách nhiệm theo dõi,
- nếu fail task, app sẽ notify cho bạn bè,
- bạn bè có thể thả react ngay từ notification,
- toàn bộ sự kiện hiển thị lại trên feed,
- người dùng duy trì streak,
- khi mất streak có thể xem rewarded ads để revive streak.

## 1.4. Giá trị cốt lõi

Ứng dụng không chỉ là “todo list”, mà là **social accountability system**:

- Todo để lập kế hoạch.
- Social để tạo áp lực nhẹ và phản hồi cảm xúc.
- Streak để hình thành thói quen.
- Feed để tạo vòng lặp quay lại ứng dụng.
- Rewarded ads để monetization mà vẫn gắn vào core loop.

## 1.5. Mục tiêu business

- Tăng daily engagement và D7/D30 retention.
- Tăng completion rate của các task quan trọng.
- Tạo virality thông qua kết bạn, feed, reaction.
- Tạo doanh thu ban đầu từ rewarded ads.
- Mở đường cho gói premium sau này.

## 1.6. Non-goals ở giai đoạn đầu

Không nên biến sản phẩm thành:

- app quản lý dự án đội nhóm kiểu Jira/Trello,
- mạng xã hội full-scale với chat/phòng cộng đồng phức tạp,
- task delegation nhiều vai trò,
- productivity suite đa tích hợp quá sớm.

---

# 2) Phạm vi sản phẩm

## 2.1. Nền tảng

- Mobile app bằng **Flutter**.
- Hỗ trợ **iOS + Android**.
- Backend bằng **Spring Boot**.
- Admin/internal tool có thể là web đơn giản riêng, không bắt buộc Flutter.

## 2.2. Đăng nhập

- **Email/password**
- Verify email
- Forgot password / reset password
- Session bằng JWT + refresh token

## 2.3. Social model

- Kết bạn kiểu **2 chiều** (friendship phải được accept)
- Có block, mute, remove friend
- Có thể chọn task nào được social hóa, task nào private

## 2.4. Mô hình social visibility

Mỗi task/accountability event cần có visibility rõ ràng:

- **Private**: chỉ người dùng thấy
- **Selected Friends**: chỉ nhóm bạn được chọn nhận fail notification và thấy trên feed
- **All Friends**: toàn bộ bạn bè thấy

Khuyến nghị mặc định: **Selected Friends**.

---

# 3) Đối tượng người dùng

## 3.1. Persona chính

### Persona A – Self-improver

- Muốn duy trì kỷ luật cá nhân
- Dễ trì hoãn
- Thích streak, habit, gamification

### Persona B – Accountability seeker

- Cần áp lực xã hội
- Muốn bạn bè “chứng kiến” nếu mình fail
- Chấp nhận bị react hoặc trêu nhẹ

### Persona C – Supportive friend

- Muốn theo dõi bạn bè
- Thích thả react nhanh, comment ngắn
- Không muốn bị spam quá nhiều

---

# 4) Nguyên tắc thiết kế sản phẩm

1. **Sự thật lịch sử không bị xóa**
   Một khi failure event đã publish thì không được “biến mất” một cách lặng lẽ chỉ vì người dùng sửa task.

2. **Revive streak không được giả tạo**
   Revive chỉ khôi phục streak, không rewrite lịch sử fail.

3. **Social pressure phải có kiểm soát**
   Mặc định nên là “supportive”, không toxic.

4. **Privacy phải đủ mạnh**
   Có tùy chọn ẩn nội dung task trên lock screen/feed nếu task nhạy cảm.

5. **Task logic phải đơn giản nhưng chống lách luật**
   Deadline edit, snooze, reschedule phải có rule rõ ràng.

---

# 5) Khái niệm cốt lõi

## 5.1. Task Template

Định nghĩa một task/habit:

- title
- description
- due time / recurrence
- grace period
- accountability mode
- selected audience
- count toward streak hay không
- proof required hay không

## 5.2. Task Occurrence

Mỗi lần task cần được làm.
Ví dụ: “Read 20 pages daily” sẽ sinh ra 1 occurrence mỗi ngày.

## 5.3. Failure Event

Được sinh ra khi occurrence hết hạn mà chưa hoàn thành:

- snapshot title
- snapshot due time
- snapshot audience
- fail time
- streak impact
- event visibility
- reaction set

## 5.4. Main Streak

Streak cấp ứng dụng, dùng để gamify hành vi lâu dài.

## 5.5. Quick Reaction

React từ notification bar phải là **preset action**, không phải emoji tùy ý nhập tự do.
Lý do: để hoạt động tương thích tốt trên cả Android và iOS.

---

# 6) Core loop sản phẩm

## 6.1. Core loop chính

1. User tạo task có accountability
2. Chọn deadline và bạn bè theo dõi
3. App nhắc trước deadline
4. User hoàn thành hoặc fail
5. Nếu fail, bạn bè nhận notification
6. Bạn bè react/comment
7. Event xuất hiện trên feed
8. User quay lại app, thấy phản hồi xã hội
9. User tạo task mới hoặc cố gắng phục hồi streak
10. Vòng lặp lặp lại

## 6.2. Social loop

1. User A fail task
2. Friend B react từ notification
3. A mở app xem ai react
4. A thấy feed của bạn bè khác
5. A gửi thêm friend request / tạo challenge
6. Bản thân A càng gắn với app hơn

## 6.3. Monetization loop

1. User mất streak
2. App hiển thị revive option
3. User xem rewarded ad
4. Streak được revive
5. User quay lại hành vi chính
6. App tạo doanh thu mà không quá lệch khỏi core use case

---

# 7) Phạm vi chức năng chi tiết

# 7.1. Module A – Authentication & Account

## A1. Đăng ký

Thông tin:

- email
- password
- confirm password
- display name
- username (nên có, để social dễ hơn)

Rule:

- email unique
- username unique
- password tối thiểu 8 ký tự, có chữ + số
- email verification required trước khi dùng social features

## A2. Đăng nhập

- email + password
- remember me
- refresh token flow

## A3. Quên mật khẩu

- nhập email
- gửi email reset
- link reset có TTL

## A4. Verify email

- gửi mail verify sau signup
- resend verify email có rate limit
- user chưa verify vẫn có thể dùng task private ở mức cơ bản
- user chưa verify **không** được:
  - gửi friend request
  - publish social event
  - comment/react social

## A5. Quản lý account

- logout thiết bị hiện tại
- logout all devices
- change password
- delete account
- export data

## A6. Hồ sơ cá nhân

- avatar
- display name
- username
- bio ngắn
- timezone
- language
- privacy settings
- reaction mode preference

---

# 7.2. Module B – Onboarding

## B1. Onboarding sau signup

Các bước đề xuất:

1. Chọn mục tiêu chính: học tập / sức khỏe / công việc / đọc sách / thể dục
2. Chọn timezone
3. Bật notification permission
4. Chọn style accountability:
   - private
   - selected friends
   - all friends

5. Tạo task đầu tiên
6. Mời bạn bè

## B2. Giá trị của onboarding

- giúp user hiểu app không chỉ là todo
- đưa user vào social loop ngay từ ngày đầu
- tăng activation rate

---

# 7.3. Module C – Friend / Social Graph

## C1. Kết bạn

Cách kết bạn:

- tìm bằng username
- tìm bằng email nếu người kia bật “discover by email”
- share profile link/invite code

Flow:

- send friend request
- accept / decline
- cancel request sent
- view incoming/outgoing requests

## C2. Trạng thái quan hệ

- none
- request_sent
- request_received
- friends
- blocked
- muted

## C3. Hành vi với bạn bè

- unfriend
- mute fail notifications từ người này
- block người dùng
- report abuse

## C4. Rule quan trọng

- Chỉ **mutual friends** mới được vào audience mặc định của fail notification
- User không thể thêm người đang block mình
- Người bị block:
  - không thấy feed của nhau
  - không gửi react/comment
  - không gửi friend request

## C5. Tùy chọn social circles

Không bắt buộc ở MVP, nhưng nên thiết kế data model hỗ trợ sau này:

- close friends
- accountability circle
- study buddies
- gym buddies

---

# 7.4. Module D – Task Management

## D1. Tạo task

Field đề xuất:

- title (required)
- description
- category/tag
- one-time hoặc recurring
- due date / due time
- recurrence rule
- reminder settings
- grace period
- priority
- estimated duration
- subtasks/checklist
- proof required
- accountability enabled?
- audience
- count toward streak?
- success share on/off
- sensitive content flag
- task alias for social display (tùy chọn)

Ví dụ:

- title thực: “Nộp CV cho công ty X”
- social alias: “Nộp hồ sơ”

## D2. Loại task

- One-time task
- Recurring daily
- Recurring weekly
- Custom recurring (ví dụ: Thứ 2-4-6)
- Habit-like recurring

## D3. Trạng thái task occurrence

Khuyến nghị dùng các trạng thái sau:

- `SCHEDULED`
- `ACTIVE`
- `COMPLETED_ON_TIME`
- `FAILED`
- `COMPLETED_LATE`
- `CANCELLED`
- `ARCHIVED`

Có thể thêm:

- `SKIPPED` ở phase sau
- `SNOOZED` nếu muốn tách rõ

## D4. Checklist/subtasks

- Task có thể có nhiều subtasks
- Có thể cấu hình:
  - parent task chỉ complete khi tất cả subtasks complete
  - hoặc cho phép complete cha độc lập

Khuyến nghị MVP:

- parent complete khi tất cả subtasks required đã xong

## D5. Reminder

Cho phép chọn nhiều mốc:

- 1 ngày trước
- 1 giờ trước
- 15 phút trước
- khi bắt đầu risk window

## D6. Chỉnh sửa task

Rule đề xuất:

- Task chưa tới lock window: được edit bình thường
- Task đã vào lock window: hạn chế đổi deadline/accountability settings
- Task đã fail: không được sửa để “xóa” sự kiện fail

### Lock window

Khuyến nghị:

- mặc định **60 phút trước due time** cho accountable tasks

Trong lock window:

- vẫn có thể sửa title/description
- **không** được đổi due time nếu task đang count toward streak + accountability enabled
- không được đổi audience để tránh lách social penalty

## D7. Delete / archive

- Xóa task template chỉ ảnh hưởng future occurrences
- Historical occurrences vẫn giữ
- Failure event đã publish vẫn giữ nguyên

## D8. Proof of completion

Tùy chọn:

- text note
- photo proof
- checklist proof

MVP có thể bắt đầu bằng:

- text note + optional photo upload

Rule:

- proof không bắt buộc cho mọi task
- task có proof_required mà không gửi proof vẫn có thể complete nếu business cho phép, nhưng event có thể gắn nhãn “không có proof”
- hoặc strict hơn: thiếu proof = chưa hoàn tất
  Khuyến nghị MVP: **proof optional but supported**, phase sau mới strict.

---

# 7.5. Module E – Accountability / Failure Engine

Đây là trái tim sản phẩm.

## E1. Failure condition

Một occurrence được tính là fail khi:

- current time > due_at + grace_period
- status chưa phải `COMPLETED_ON_TIME`

## E2. Grace period

- mặc định 10 phút
- cho phép user chọn 0 / 5 / 10 / 15 / 30 phút
- max 60 phút

Khuyến nghị:

- default = 10 phút

## E3. Failure event generation

Khi fail xảy ra, backend thực hiện:

1. update occurrence = `FAILED`
2. tạo `AccountabilityEvent`
3. fan-out event vào feed cho audience
4. push notification cho audience
5. cập nhật streak ledger
6. mở entitlement revive streak nếu eligible

## E4. Snapshot logic

Failure event phải lưu snapshot:

- task_title_snapshot
- social_alias_snapshot
- due_at_snapshot
- failed_at
- audience_snapshot
- visibility_snapshot
- streak_before
- streak_after
- reaction_mode_snapshot

Lý do:

- task có thể bị sửa/xóa sau đó
- feed và notification cần lịch sử nhất quán

## E5. Late completion

Sau khi fail, user vẫn có thể chọn:

- bỏ qua luôn
- complete muộn

Khi complete muộn:

- occurrence chuyển thành `COMPLETED_LATE`
- failure event **không bị xóa**
- event được cập nhật trạng thái “đã hoàn thành muộn”
- feed có thể hiện badge “Late recovery”

Đây là logic rất quan trọng để không phá tính trung thực.

## E6. Failure severity mode

Mỗi task có thể cấu hình:

### Soft Accountability

- notify selected friends
- hiển thị trên feed selected friends
- reaction support-centered

### Hard Accountability

- notify selected friends ngay
- feed visibility mạnh hơn
- có thể pin trong 24h ở feed của owner
  Nên để phase sau vì khá nặng về social pressure

### Private

- không socialize
- chỉ ảnh hưởng self tracking

Khuyến nghị MVP:

- Private
- Selected Friends

## E7. Sensitive task mode

Với task nhạy cảm:

- lock screen notification chỉ hiện generic text
- feed có thể dùng alias thay vì title thật

Ví dụ:

- title thật: “Gọi cho bác sĩ tâm lý”
- alias: “Personal task”

## E8. Quiet hours

Để tránh spam:

- mỗi user có quiet hours nhận push từ bạn bè
- nếu fail event rơi vào quiet hours của người nhận:
  - push có thể trì hoãn hoặc gửi silent/in-app
  - sáng hôm sau gửi summary
    Khuyến nghị MVP:

- áp dụng cho social notifications không critical

---

# 7.6. Module F – Notification System

## F1. Notification types

- friend request received
- friend request accepted
- task reminder
- task about to fail / at-risk
- friend failed a task
- someone reacted to your event
- someone commented on your event
- streak milestone
- streak broken
- streak revive available
- weekly recap

## F2. Failure notification payload

Ví dụ:

- “Minh vừa fail một task. Thả react?”
- “Minh vừa fail ‘Gym 6AM’.”
  Tùy vào privacy setting của owner.

## F3. Quick reaction từ notification bar

Do giới hạn OS, thiết kế đúng sẽ là:

- 2–3 action button preset
- 1 action “View”

Ví dụ preset:

- 💪 Cố lên
- 👀 Theo dõi
- ❤️ Đồng cảm

Nếu user bật playful mode:

- 😅 Oops
- 💪 Come back
- 👀 I’m watching

### Rule

- 1 user chỉ có **1 reaction hiện tại** trên 1 event
- reaction có thể đổi
- phản hồi từ notification phải idempotent
- event reaction count cập nhật real-time/in-app khi có thể

## F4. In-app notification center

Lưu lịch sử:

- chưa đọc / đã đọc
- deeplink vào event/task/friend request
- phân loại theo type

## F5. Push delivery

Đề xuất kỹ thuật:

- Firebase Cloud Messaging cho Android
- APNs qua FCM hoặc direct APNs cho iOS
- device token management
- retry policy
- dead-letter log cho push fail

---

# 7.7. Module G – Feed / News Feed

## G1. Mục tiêu của feed

- tái hiện social consequence
- tạo thói quen quay lại app
- tăng tương tác giữa bạn bè
- biến failure/success thành “nội dung”

## G2. Loại feed item

MVP nên có:

- task failed
- task completed late
- streak milestone
- success shared (optional)
- friend joined (optional)
- weekly challenge result (phase sau)

## G3. Feed tabs

Khuyến nghị:

- **Friends**
- **Mine**

## G4. Nội dung card

- avatar
- display name / username
- event text
- task alias hoặc title
- due/failed time
- streak impact
- reaction summary
- comment count
- CTA react/comment/view detail

## G5. Sort

MVP:

- chronological descending

Phase sau:

- ranking theo closeness, recency, interaction, mutual engagement

## G6. Comment

- flat comments là đủ cho MVP
- không cần nested thread sâu
- mention user: phase sau

## G7. Retention của feed item

- hiển thị prominent 30 ngày
- archive history lâu dài ở profile/activity

## G8. Report / moderation

Mỗi event/comment có:

- report abuse
- hide post
- mute user
- block user

---

# 7.8. Module H – Streak, Gamification, Hook Systems

## H1. Main streak – định nghĩa khuyến nghị

Để logic gọn và mạnh, dùng **day-based streak**:

Một ngày được tính là “pass” khi:

- mọi occurrence có `count_toward_streak = true` đến hạn trong ngày đó đều hoàn thành đúng hạn,
- và không có failure không được revive/freeze cứu.

Một ngày **không làm gì** nhưng cũng **không có streak-eligible task** là ngày neutral, không làm đứt streak.

## H2. Tại sao day-based hợp lý hơn task-count streak

- user dễ hiểu hơn
- gần với mental model của habit app
- dễ marketing: “7-day streak”, “30-day streak”
- phù hợp cơ chế daily recap

## H3. Streak state trong ngày

UI nên tách:

- Current streak: số ngày hiện có
- Today status:
  - Pending
  - Safe
  - Failed
  - Revived

Lý do: trong ngày có thể vẫn còn task chưa tới hạn.

## H4. Task-specific streak

Có thể support ở level phụ:

- từng recurring task có chuỗi riêng
- không cần đưa ra màn Home quá mạnh
- hữu ích ở task detail

## H5. Milestones

- 3 ngày
- 7 ngày
- 14 ngày
- 30 ngày
- 50 ngày
- 100 ngày
- 365 ngày

Milestone có thể tạo:

- badge
- feed item
- animation
- share card

## H6. Hook mechanisms đề xuất

### Hook MVP

1. **Main streak**
2. **Milestone badges**
3. **Near-deadline warning**
4. **Friend reaction**
5. **Weekly recap**
6. **Rewarded revive**

### Hook phase sau

1. **Roast Mode**
   User opt-in cho phép reaction playful hơn.

2. **Streak Freeze**
   Mỗi tuần có 1 “lá chắn”, auto cứu 1 lần miss.

3. **Friend Rescue Token**
   Bạn bè có thể “cứu tinh thần” cho bạn, nhưng không xóa fail, chỉ unlock bonus/challenge.

4. **Comeback Mission**
   Sau khi fail, app đề xuất mission 3 ngày comeback để lấy lại morale.

5. **Accountability Score**
   Điểm 0–100 dựa trên:
   - on-time completion rate
   - số lần revive
   - độ ổn định streak
   - mức độ tương tác xã hội lành mạnh

6. **Weekly Squad Challenge**
   Nhóm bạn cùng giữ streak 7 ngày.

7. **Mystery Reward**
   Sau một số cột mốc, user nhận card/badge ngẫu nhiên.

Khuyến nghị rất mạnh:
**Không nên quá tay với hook ở MVP**. Social fail + feed + streak đã đủ mạnh.

---

# 7.9. Module I – Rewarded Ads & Streak Revive

## I1. Use case

User vừa mất streak do fail occurrence và muốn cứu streak.

## I2. Eligibility rule

User eligible revive khi:

- vừa mất Main Streak
- event gây mất streak còn trong revive window
- streak đó chưa được revive trước đó
- user chưa vượt limit revive
- ad verification hợp lệ

## I3. Revive window

Khuyến nghị:

- trong vòng **24 giờ** kể từ lúc fail

## I4. Revive limit

Khuyến nghị cân bằng:

- tối đa **1 lần/ngày**
- tối đa **3 lần/30 ngày**

Điều này giữ streak còn giá trị, không bị lạm dụng.

## I5. Revive effect

Revive sẽ:

- khôi phục Main Streak
- gắn cờ event là `streak_revived = true`
- hiển thị badge “streak revived”

Revive sẽ **không**:

- xóa failure event
- xóa reaction/comment
- thu hồi notification đã gửi
- đổi status occurrence từ FAIL sang ON_TIME

## I6. Flow kỹ thuật

1. Client gọi kiểm tra eligibility
2. Backend tạo revive session / token
3. Client load rewarded ad
4. User xem xong ad
5. Ad network gọi server-side verification
6. Backend validate
7. Backend commit revive
8. Client refresh streak state

## I7. Anti-fraud

- chỉ dùng server-side verification
- idempotency key cho mỗi revive attempt
- log ad network payload
- rate limit
- chống callback trùng lặp

## I8. UI/UX

Sau fail, màn hình state nên hiện:

- “Bạn vừa mất streak 12 ngày”
- “Bạn có thể khôi phục bằng cách xem 1 rewarded ad”
- deadline còn lại của revive window
- note rõ: “Khôi phục streak không xóa việc fail task”

---

# 7.10. Module J – Settings, Privacy, Safety

## J1. Privacy settings

- discoverable by username: on/off
- discoverable by email: on/off
- default audience for failure events
- default success sharing
- show full task title in notification: on/off
- allow playful reactions: on/off
- quiet hours
- hide from specific friends
- sensitive task alias default

## J2. Safety controls

- mute a friend
- block a friend
- restrict reactions to supportive only
- report comment/event
- filter abusive keywords in comments
- internal moderation queue

## J3. Ethical guardrail

Vì app có tính “social shame”, cần mặc định là:

- supportive reactions
- selected friends only
- generic lock-screen content
- no public-global feed

---

# 7.11. Module K – Admin / Moderation / Ops

## K1. Admin capabilities

- search user
- suspend/ban user
- review reports
- moderate comments
- moderate avatars/display names
- view event/reaction logs
- track ad revive abuse
- manage feature flags
- manage reaction presets

## K2. Dashboard cần có

- DAU/WAU/MAU
- task created
- task completed on time
- task failed
- fail-to-react ratio
- feed engagement
- revive usage
- push delivery rate
- D1/D7/D30 retention

---

# 8) Business Rules chi tiết

Dưới đây là bộ rule nên được mã hóa thành business rules thống nhất.

## BR-01

**Server time là source of truth** cho fail evaluation.

## BR-02

User chưa verify email không được dùng social features.

## BR-03

Friendship phải là mutual mới được chọn làm accountability audience.

## BR-04

Mỗi task occurrence khi sinh ra phải có snapshot accountability settings.

## BR-05

Occurrence fail khi quá `due_at + grace_period` mà chưa `COMPLETED_ON_TIME`.

## BR-06

Khi fail, phải tạo `Failure Event` immutable.

## BR-07

Event immutable về mặt lịch sử; chỉ được bổ sung trạng thái như `COMPLETED_LATE`, `REVIVED`.

## BR-08

User chỉ có 1 active reaction cho mỗi event; reaction mới sẽ overwrite reaction cũ.

## BR-09

Reaction từ push notification phải hoạt động idempotent.

## BR-10

Revive chỉ restore streak, không xóa fail history.

## BR-11

Một lost streak chỉ revive được 1 lần.

## BR-12

Accountable task không được đổi deadline trong lock window.

## BR-13

Delete task template không xóa historical occurrences và event đã publish.

## BR-14

Blocked users không nhìn thấy feed item của nhau.

## BR-15

Muted friend không nhận push, nhưng vẫn có thể thấy feed nếu quan hệ chưa block.

## BR-16

Task marked `sensitive` mặc định không hiển thị title đầy đủ trên lock screen.

## BR-17

Comment/reaction vi phạm có thể bị admin soft-delete, nhưng audit log phải giữ.

## BR-18

Recurring task được generate trước cho một cửa sổ thời gian đủ dùng, ví dụ 30 ngày.

## BR-19

Timezone tại thời điểm event phải được snapshot để tránh sai streak khi user đổi timezone.

## BR-20

Các thay đổi quan trọng như edit deadline, revive, fail event, block user phải có audit log.

---

# 9) User flows chính

# 9.1. Flow 1 – Signup → Onboarding → Tạo task đầu tiên

1. User cài app
2. Đăng ký bằng email
3. Verify email
4. Chọn timezone + notification permission
5. Tạo task đầu tiên
6. Chọn accountability on/off
7. Chọn selected friends hoặc để private
8. Task lên lịch thành công

## 9.2. Flow 2 – Task fail → Notify friends → React

1. Occurrence đến hạn
2. User chưa complete
3. Hệ thống chờ hết grace period
4. Hệ thống mark FAILED
5. Tạo failure event
6. Fan-out feed
7. Push bạn bè
8. Friend B bấm react từ notification
9. Owner nhận in-app/push “B vừa react vào fail event của bạn”

## 9.3. Flow 3 – Fail rồi complete muộn

1. Task fail
2. Event đã publish
3. User thực hiện task sau đó
4. Bấm “Complete late”
5. Occurrence đổi sang `COMPLETED_LATE`
6. Event update badge “Đã hoàn thành muộn”

## 9.4. Flow 4 – Mất streak → Revive bằng ads

1. Failure event làm Main Streak bị break
2. App hiển thị revive option
3. User xem ad
4. Server xác thực reward
5. Main Streak restored
6. Event hiển thị tag “Revived”

## 9.5. Flow 5 – Kết bạn

1. User tìm username
2. Gửi friend request
3. Người kia accept
4. Hai bên thành friends
5. Có thể chọn nhau vào accountability audience

## 9.6. Flow 6 – Privacy cho task nhạy cảm

1. User tạo task
2. Bật `Sensitive`
3. Điền alias social
4. Khi fail:
   - lock screen chỉ hiện generic text
   - feed hiện alias thay vì title đầy đủ

---

# 10) Danh sách màn hình ứng dụng

## Auth

- Splash
- Login
- Register
- Verify Email
- Forgot Password
- Reset Password

## Main app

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
- Profile
- Settings
- Streak Center / Progress Screen

## Optional internal

- Report/Moderation web panel

---

# 11) Data model đề xuất

Dưới đây là bộ entity chính.

## 11.1. User

- id
- email
- password_hash
- email_verified_at
- status
- timezone
- language
- created_at
- deleted_at

## 11.2. UserProfile

- user_id
- username
- display_name
- avatar_url
- bio
- discover_by_email
- discover_by_username
- reaction_mode
- default_failure_visibility
- quiet_hours
- sensitive_notification_default

## 11.3. FriendRequest

- id
- sender_id
- receiver_id
- status
- created_at
- responded_at

## 11.4. Friendship

- id
- user_a_id
- user_b_id
- created_at

## 11.5. UserBlock

- id
- blocker_id
- blocked_id
- created_at

## 11.6. UserMutePreference

- id
- owner_user_id
- muted_user_id
- mute_fail_notifications
- mute_reaction_notifications

## 11.7. TaskTemplate

- id
- owner_id
- title
- description
- category
- recurrence_rule
- due_time_default
- grace_period_minutes
- accountability_enabled
- visibility_mode
- count_toward_streak
- success_share_enabled
- proof_required
- sensitive_flag
- social_alias
- lock_window_minutes
- is_active
- created_at
- updated_at

## 11.8. TaskSubtask

- id
- task_template_id
- title
- is_required
- sort_order

## 11.9. TaskOccurrence

- id
- task_template_id
- owner_id
- scheduled_for_date
- due_at
- status
- completed_at
- failed_at
- late_completed_at
- checklist_snapshot
- policy_snapshot_json
- created_at
- updated_at

## 11.10. TaskProof

- id
- occurrence_id
- proof_type
- text_note
- media_url
- created_at

## 11.11. AccountabilityEvent

- id
- owner_id
- occurrence_id
- event_type (`FAILED`, `LATE_COMPLETED`, `STREAK_MILESTONE`, `SUCCESS_SHARED`)
- title_snapshot
- alias_snapshot
- due_at_snapshot
- failed_at_snapshot
- visibility_snapshot
- audience_snapshot_json
- reaction_mode_snapshot
- streak_before
- streak_after
- streak_revived
- status
- created_at
- updated_at

## 11.12. EventReaction

- id
- event_id
- user_id
- reaction_code
- source (`PUSH_ACTION`, `IN_APP`)
- created_at
- updated_at

## 11.13. EventComment

- id
- event_id
- user_id
- content
- status
- created_at
- updated_at

## 11.14. FeedItem

Có 2 hướng thiết kế:

- fan-out-on-write
- fan-out-on-read

MVP khuyến nghị:

- `FeedItem(id, recipient_user_id, event_id, created_at, rank_score)`
  Dễ tối ưu UX hơn ban đầu.

## 11.15. StreakLedger

- id
- user_id
- date_key
- streak_status (`PENDING`, `PASSED`, `FAILED`, `REVIVED`, `NEUTRAL`)
- source_event_id
- streak_value_after
- created_at

## 11.16. RewardedAdRevive

- id
- user_id
- event_id
- revive_token
- ad_network
- verification_status
- rewarded_at
- created_at

## 11.17. DeviceToken

- id
- user_id
- platform
- push_token
- app_version
- active

## 11.18. NotificationLog

- id
- recipient_user_id
- notification_type
- entity_type
- entity_id
- channel
- delivery_status
- sent_at
- read_at

## 11.19. AbuseReport

- id
- reporter_id
- target_type
- target_id
- reason
- status
- created_at

## 11.20. AuditLog

- id
- actor_user_id
- action_type
- entity_type
- entity_id
- old_value_json
- new_value_json
- created_at

---

# 12) API khung cho Spring Boot

Khuyến nghị dùng **REST API** cho MVP, realtime dùng WebSocket hoặc polling nhẹ cho feed/reaction.

## 12.1. Auth

- `POST /api/v1/auth/register`
- `POST /api/v1/auth/verify-email`
- `POST /api/v1/auth/resend-verification`
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/forgot-password`
- `POST /api/v1/auth/reset-password`
- `POST /api/v1/auth/logout`

## 12.2. Profile

- `GET /api/v1/me`
- `PATCH /api/v1/me`
- `PATCH /api/v1/me/privacy`
- `PATCH /api/v1/me/notification-preferences`

## 12.3. Friend

- `GET /api/v1/users/search?q=`
- `POST /api/v1/friends/requests`
- `GET /api/v1/friends/requests/incoming`
- `GET /api/v1/friends/requests/outgoing`
- `POST /api/v1/friends/requests/{id}/accept`
- `POST /api/v1/friends/requests/{id}/decline`
- `DELETE /api/v1/friends/{friendUserId}`
- `POST /api/v1/users/{id}/mute`
- `POST /api/v1/users/{id}/block`

## 12.4. Tasks

- `POST /api/v1/tasks`
- `GET /api/v1/tasks`
- `GET /api/v1/tasks/{id}`
- `PATCH /api/v1/tasks/{id}`
- `DELETE /api/v1/tasks/{id}`
- `GET /api/v1/task-occurrences?from=&to=`
- `GET /api/v1/task-occurrences/{id}`
- `POST /api/v1/task-occurrences/{id}/complete`
- `POST /api/v1/task-occurrences/{id}/complete-late`
- `POST /api/v1/task-occurrences/{id}/proof`

## 12.5. Feed / Events

- `GET /api/v1/feed?tab=friends&cursor=`
- `GET /api/v1/events/{id}`
- `POST /api/v1/events/{id}/react`
- `DELETE /api/v1/events/{id}/react`
- `GET /api/v1/events/{id}/comments`
- `POST /api/v1/events/{id}/comments`
- `POST /api/v1/events/{id}/report`

## 12.6. Streak

- `GET /api/v1/streaks/me`
- `GET /api/v1/streaks/history`
- `GET /api/v1/streaks/revive-eligibility?eventId=`
- `POST /api/v1/streaks/revive/start`
- `POST /api/v1/streaks/revive/confirm`

## 12.7. Notifications

- `POST /api/v1/devices/push-token`
- `GET /api/v1/notifications`
- `POST /api/v1/notifications/{id}/read`
- `POST /api/v1/notifications/read-all`

## 12.8. Ads

- `POST /api/v1/ads/rewarded/session`
- `POST /api/v1/ads/rewarded/verify-callback`
  Endpoint này lý tưởng là server-to-server từ ad network.

---

# 13) Payload gợi ý cho các API quan trọng

## 13.1. Create task request

```json
{
  "title": "Gym 6AM",
  "description": "Cardio 30 minutes",
  "category": "health",
  "type": "RECURRING",
  "dueAt": "2026-04-12T06:00:00+07:00",
  "recurrenceRule": "FREQ=DAILY",
  "gracePeriodMinutes": 10,
  "accountabilityEnabled": true,
  "visibilityMode": "SELECTED_FRIENDS",
  "audienceUserIds": ["u2", "u3"],
  "countTowardStreak": true,
  "proofRequired": false,
  "sensitiveFlag": false,
  "socialAlias": null,
  "lockWindowMinutes": 60,
  "reminders": [1440, 60, 15]
}
```

## 13.2. React event request

```json
{
  "reactionCode": "SUPPORT"
}
```

## 13.3. Revive start request

```json
{
  "eventId": "evt_123"
}
```

## 13.4. Event response sample

```json
{
  "id": "evt_123",
  "type": "FAILED",
  "owner": {
    "id": "u1",
    "displayName": "Minh",
    "avatarUrl": "..."
  },
  "taskTitle": "Gym 6AM",
  "socialAlias": null,
  "failedAt": "2026-04-12T06:11:00+07:00",
  "visibility": "SELECTED_FRIENDS",
  "streakBefore": 12,
  "streakAfter": 0,
  "streakRevived": false,
  "lateCompleted": false,
  "reactionSummary": {
    "SUPPORT": 3,
    "WATCHING": 1
  }
}
```

---

# 14) Kiến trúc backend đề xuất cho Spring Boot

## 14.1. Nên đi theo modular monolith trước

Thay vì microservice ngay từ đầu, nên dùng:

- **Spring Boot modular monolith**
- module hóa theo domain

Lý do:

- team nhỏ làm nhanh hơn
- transaction đơn giản hơn
- debug dễ hơn
- chưa cần network complexity giữa services

## 14.2. Module backend

- Auth Module
- User/Profile Module
- Friend Module
- Task Module
- Occurrence Scheduler Module
- Accountability/Event Module
- Feed Module
- Notification Module
- Streak Module
- Rewarded Ads Module
- Moderation Module
- Analytics/Event Tracking Module

## 14.3. Database

Khuyến nghị:

- **PostgreSQL** cho transactional data
- **Redis** cho caching, rate limit, short-lived tokens, possibly delayed jobs nhẹ
- Object storage: S3/MinIO cho avatar/proof media

## 14.4. Due job / fail evaluation

Có 2 hướng:

### Hướng MVP

- scheduler chạy mỗi phút
- query occurrences tới hạn
- evaluate fail
- tạo events

### Hướng scale hơn

- delayed queue / job queue
- mỗi occurrence tạo scheduled job riêng
- worker process đánh dấu fail

MVP khuyến nghị:

- scheduler + indexing tốt là đủ

## 14.5. Push architecture

- event phát sinh domain event
- notification worker xử lý fan-out
- lưu NotificationLog
- gửi FCM/APNs
- retry có backoff

## 14.6. Feed architecture

MVP:

- fan-out-on-write cho audience tương đối nhỏ
- mỗi failure event tạo feed item cho từng friend trong audience

Phase sau:

- cân nhắc hybrid feed model nếu scale lớn

## 14.7. Security

- BCrypt hoặc Argon2 cho password hash
- JWT access token ngắn hạn
- refresh token rotation
- rate limit login, resend verify, friend request
- audit log các action nhạy cảm
- validate ownership tại mọi endpoint

---

# 15) Kiến trúc mobile Flutter đề xuất

## 15.1. App structure

Khuyến nghị architecture theo feature:

- auth
- onboarding
- tasks
- friends
- feed
- notifications
- profile
- streak
- ads

## 15.2. State management

- Riverpod hoặc BLoC
  Khuyến nghị: **Riverpod** nếu team muốn tốc độ và code gọn
  Khuyến nghị: **BLoC** nếu team mạnh về event/state formal

## 15.3. Network & local

- Dio cho HTTP
- go_router cho navigation
- Firebase Messaging cho push
- flutter_local_notifications cho local handling
- local cache bằng Hive/Isar cho profile/task cache

## 15.4. Deep link

Cần support deep link tới:

- event detail
- task detail
- friend request
- streak screen

## 15.5. Platform caveat cho quick reactions

- Android hỗ trợ action button linh hoạt hơn
- iOS hỗ trợ predefined notification actions, nhưng hạn chế hơn
  Vì vậy BA/UX phải đóng gói quick react thành **preset actions**, không phải freeform emoji picker.

---

# 16) Non-functional requirements

## 16.1. Performance

- common API p95 < 300ms
- feed first load < 2s trong điều kiện bình thường
- fail notification được gửi trong vòng < 60s sau khi fail event sinh ra

## 16.2. Availability

- backend target 99.9% cho core API
- queue/retry cho push

## 16.3. Scalability

Thiết kế sẵn cho:

- 100k MAU ở giai đoạn đầu
- feed fan-out có thể scale dần bằng async jobs

## 16.4. Security

- email verification
- password hashing
- TLS everywhere
- rate limiting
- token revocation
- audit logs

## 16.5. Privacy

- task title masking
- discoverability control
- block/mute/report
- export/delete account
- retention policy

## 16.6. Accessibility

- font scaling
- dark mode
- high contrast
- screen reader labels cho actions chính

## 16.7. Localization

- hỗ trợ i18n
- timezone-aware scheduling
- format ngày giờ theo locale

---

# 17) Logging, analytics và KPI

## 17.1. Product analytics events

- sign_up_completed
- email_verified
- onboarding_completed
- task_created
- task_completed_on_time
- task_failed
- fail_notification_sent
- fail_notification_opened
- fail_reaction_added
- feed_opened
- event_commented
- streak_broken
- streak_revive_started
- streak_revive_success
- streak_milestone_reached
- friend_request_sent
- friend_request_accepted

## 17.2. KPI chính

- Activation rate
- Tasks/user/day
- On-time completion rate
- Fail event to reaction rate
- Feed DAU
- Streak adoption rate
- Revive conversion rate
- D1/D7/D30 retention
- Avg friends per active user

---

# 18) Edge cases cần chốt sớm

## 18.1. User đổi timezone

- future occurrences dùng timezone mới
- historical event giữ snapshot timezone cũ

## 18.2. User fail rồi xóa task

- task template có thể mất
- occurrence và failure event vẫn còn

## 18.3. Friend unfriend sau khi event đã publish

- event cũ vẫn có thể giữ nếu đã được phân phối
- nhưng future notifications/feed mới không còn

## 18.4. Push action được bấm nhiều lần

- backend phải idempotent

## 18.5. Mạng yếu khi complete task sát deadline

Có 2 hướng:

- **strict server-authoritative**: chỉ tính khi server nhận trước deadline
- **hybrid client timestamp**: chấp nhận timestamp client trong một số điều kiện

Khuyến nghị MVP:

- dùng server authoritative để tránh gian lận
- truyền đạt rõ cho user rằng accountable tasks cần online
  Phase sau mới cải thiện offline strategy.

## 18.6. User xem ad xong nhưng callback lỗi

- UI hiển thị pending verification
- backend retry/resolve sau
- tuyệt đối không cộng revive ngay nếu chưa verify server-side

## 18.7. Friend bị mute

- không gửi push
- feed có thể vẫn hiện theo setting

---

# 19) MVP đề xuất

## MVP bắt buộc

1. Email signup/login/verify/reset
2. Profile cơ bản
3. Kết bạn, accept/decline/block/mute
4. Tạo one-time + recurring task
5. Reminder cơ bản
6. Fail engine với grace period
7. Failure event + selected friends notification
8. Quick react preset từ notification
9. Feed chronological
10. Comment đơn giản
11. Main streak
12. Rewarded ads revive
13. Privacy settings cơ bản
14. Admin report/moderation cơ bản
15. Analytics events cơ bản

## Phase 2

1. Sensitive task alias hoàn chỉnh
2. Task proof photo/text
3. Completed late badge nâng cao
4. Success sharing
5. Streak freeze
6. Comeback mission
7. Close friends / circles
8. Weekly recap đẹp hơn
9. Ranking feed
10. Friend rescue token

## Phase 3

1. Squad challenges
2. Accountability score
3. Leaderboards
4. Premium subscription
5. Calendar sync
6. AI coach / smart nudges

---

# 20) Các quyết định sản phẩm tôi khuyến nghị chốt ngay

Đây là những quyết định nên khóa sớm để cả team đi thống nhất:

## Quyết định 1

**Default audience = Selected Friends**, không phải All Friends.

## Quyết định 2

**Quick reaction mặc định chỉ supportive**, playful/roast là opt-in.

## Quyết định 3

**Failure event là immutable object riêng**.

## Quyết định 4

**Revive streak không xóa fail history**.

## Quyết định 5

**Lock screen mặc định ẩn title task nếu chưa user cho phép hiển thị đầy đủ**.

## Quyết định 6

**Grace period mặc định 10 phút**.

## Quyết định 7

**Lock window mặc định 60 phút trước deadline** cho accountable tasks.

## Quyết định 8

**Rewarded revive window = 24h**, limit **1/ngày, 3/30 ngày**.

## Quyết định 9

**Backend đi theo modular monolith Spring Boot**, chưa microservices.

## Quyết định 10

**Feed MVP là chronological**, chưa ranking phức tạp.

---

# 21) Ví dụ end-to-end scenario

Đây là scenario mẫu để team hình dung logic xuyên suốt.

### Tình huống

Minh tạo recurring task:

- “Gym 6AM”
- due 06:00 mỗi ngày
- grace 10 phút
- accountability = Selected Friends
- audience = Lan, Huy
- count toward streak = true

### Diễn biến

- 06:00: task đến hạn
- 06:10: vẫn chưa complete
- 06:11: backend mark fail
- tạo event E1
- gửi push cho Lan và Huy:
  - “Minh vừa fail ‘Gym 6AM’.”
  - action: 💪 / 👀 / View

- Lan bấm 💪 từ notification
- E1 có 1 reaction
- Feed của Lan, Huy xuất hiện card E1
- Main streak của Minh từ 12 -> 0
- Minh mở app, thấy:
  - “Bạn vừa mất streak 12 ngày”
  - “Khôi phục bằng rewarded ad trong 24h”

- Minh xem ad
- backend verify thành công
- Main streak trở lại 12
- E1 gắn badge “Streak revived”
- 07:20 Minh vẫn đi gym và bấm complete late
- occurrence = COMPLETED_LATE
- E1 update badge “Đã hoàn thành muộn”

Lịch sử vẫn trung thực:

- Minh đã fail
- bạn bè đã biết
- streak đã được cứu bằng ad
- task cuối cùng vẫn được hoàn thành muộn

---

# 22) Kết luận BA

Bản concept này có tiềm năng mạnh vì nó kết hợp được 4 thứ rất dễ gây retention:

- personal productivity,
- social accountability,
- gamification,
- monetization tự nhiên qua rewarded revive.

Điểm sống còn của sản phẩm không nằm ở todo list, mà nằm ở **logic xã hội + streak integrity + privacy control**.
Ba thứ cần làm thật chắc ngay từ bản đầu là:

1. **failure event model**,
2. **notification/react flow**,
3. **streak/revive rules**.

Bản trên đã ở mức đủ để:

- UX bắt đầu wireframe,
- backend chia module,
- Flutter chia feature,
- QA viết test scenarios,
- PM/Founder chốt MVP scope.
