# English copy review (STATUS D-008)

The canvas draws English for Today and More only. Every other English string is the developer's translation of the Arabic and needs the client's review before release. Rows for Today, More and the shell (`today_`, `more_`, `shell_`) follow the canvas.

Strings: 949. Generated from `assets/translations`; edit `en.json`, not this file.


## app (developer translation, 1)

| Key | Arabic | English |
|---|---|---|
| `app_name` | URCLINIC Clinic | URCLINIC Clinic |

## shell (canvas, 8)

| Key | Arabic | English |
|---|---|---|
| `shell_nav_label` | التنقل الرئيسي | Main navigation |
| `shell_tab_today` | اليوم | Today |
| `shell_tab_schedule` | الجدول | Schedule |
| `shell_tab_emergency` | الطوارئ | Emergency |
| `shell_tab_more` | المزيد | More |
| `shell_clinic_profile` | ملف العيادة | Clinic profile |
| `shell_settings` | الإعدادات | Settings |
| `shell_all_appointments` | كل المواعيد | All appointments |

## error (developer translation, 4)

| Key | Arabic | English |
|---|---|---|
| `error_network` | ما في اتصال بالإنترنت | No internet connection |
| `error_session_ended` | انتهت الجلسة على هالجهاز. ادخل مرة ثانية عشان تكمل. | Your session on this device has ended. Sign in again to carry on. |
| `error_conflict` | هالوقت انحجز قبل شوي | This time was just booked |
| `error_server` | صار خلل من عندنا، مو من جهازك. حاول بعد شوي. | Something went wrong on our side, not on your device. Try again shortly. |

## time (developer translation, 9)

| Key | Arabic | English |
|---|---|---|
| `time_am` | صباحًا | AM |
| `time_pm` | مساءً | PM |
| `time_minutes_ago.one` | قبل دقيقة | 1 minute ago |
| `time_minutes_ago.two` | قبل دقيقتين | (Arabic-only plural form) |
| `time_minutes_ago.few` | قبل {} دقائق | (Arabic-only plural form) |
| `time_minutes_ago.many` | قبل {} دقيقة | (Arabic-only plural form) |
| `time_minutes_ago.other` | قبل {} دقيقة | {} minutes ago |
| `time_today_at` | اليوم، {time} | Today, {time} |
| `time_yesterday_at` | أمس، {time} | Yesterday, {time} |

## date (developer translation, 30)

| Key | Arabic | English |
|---|---|---|
| `date_weekday_monday` | الاثنين | Monday |
| `date_weekday_tuesday` | الثلاثاء | Tuesday |
| `date_weekday_wednesday` | الأربعاء | Wednesday |
| `date_weekday_thursday` | الخميس | Thursday |
| `date_weekday_friday` | الجمعة | Friday |
| `date_weekday_saturday` | السبت | Saturday |
| `date_weekday_sunday` | الأحد | Sunday |
| `date_month_january` | يناير | January |
| `date_month_february` | فبراير | February |
| `date_month_march` | مارس | March |
| `date_month_april` | أبريل | April |
| `date_month_may` | مايو | May |
| `date_month_june` | يونيو | June |
| `date_month_july` | يوليو | July |
| `date_month_august` | أغسطس | August |
| `date_month_september` | سبتمبر | September |
| `date_month_october` | أكتوبر | October |
| `date_month_november` | نوفمبر | November |
| `date_month_december` | ديسمبر | December |
| `date_picker_title` | اختار التاريخ | Choose a date |
| `date_picker_range` | من اليوم لين {date} ({days} يوم) | From today until {date} ({days} days) |
| `date_picker_previous` | الشهر اللي قبل | Previous month |
| `date_picker_next` | الشهر اللي بعد | Next month |
| `date_short_sunday` | أحد | Sun |
| `date_short_monday` | اثنين | Mon |
| `date_short_tuesday` | ثلاثاء | Tue |
| `date_short_wednesday` | أربعاء | Wed |
| `date_short_thursday` | خميس | Thu |
| `date_short_friday` | جمعة | Fri |
| `date_short_saturday` | سبت | Sat |

## common (developer translation, 7)

| Key | Arabic | English |
|---|---|---|
| `common_back` | رجوع | Back |
| `common_close` | سكّر | Close |
| `common_go_back` | تراجع | Go back |
| `common_undo` | تراجع | Undo |
| `common_loading` | جاري التحميل | Loading |
| `common_retry` | حاول مرة ثانية | Try again |
| `common_list_separator` | ،  | ,  |

## header (developer translation, 3)

| Key | Arabic | English |
|---|---|---|
| `header_change_branch` | تغيير الفرع | Change branch |
| `header_notifications` | الإشعارات | Notifications |
| `header_branch_label` | {clinic} – {branch} | {clinic} – {branch} |

## auth (developer translation, 38)

| Key | Arabic | English |
|---|---|---|
| `auth_app_subtitle` | برنامج العيادات | Clinic app |
| `auth_language_label` | اللغة | Language |
| `auth_sign_in_title` | تسجيل الدخول | Log in |
| `auth_sign_in_subtitle` | بنفس إيميل وكلمة مرور موقع العيادات. | Use the same email and password as the clinic website. |
| `auth_email` | الإيميل | Email |
| `auth_email_placeholder` | name@example.com | name@example.com |
| `auth_password` | كلمة المرور | Password |
| `auth_forgot_link` | نسيت كلمة المرور؟ | Forgotten your password? |
| `auth_sign_in_button` | دخول | Log in |
| `auth_no_account` | ما عندك حساب؟ | No account? |
| `auth_register_link` | سجّل عيادتك | Register your clinic |
| `auth_error_email_missing` | اكتب الإيميل | Enter the email |
| `auth_error_password_missing` | اكتب كلمة المرور | Enter the password |
| `auth_error_credentials` | الإيميل أو كلمة المرور غلط. تأكد منهم وحاول مرة ثانية. | The email or password is wrong. Check them and try again. |
| `auth_forgot_title` | استعادة كلمة المرور | Reset your password |
| `auth_forgot_subtitle` | اكتب إيميل العيادة، ونرسل لك رابط تغيير كلمة المرور. | Enter the clinic email and we'll send you a link to change the password. |
| `auth_forgot_send` | أرسل الرابط | Send link |
| `auth_forgot_sent_title` | انرسل الرابط | Link sent |
| `auth_forgot_sent_body` | إذا الإيميل مسجّل عندنا، بيوصلك رابط تغيير كلمة المرور خلال دقائق. شيّك على الرسائل غير المرغوبة إذا ما وصل. | If the email is registered with us, a link to change the password will arrive within minutes. Check your junk folder if it doesn't. |
| `auth_back_to_sign_in` | رجوع لتسجيل الدخول | Back to log in |
| `auth_forgot_resend` | ما وصلني، أرسل مرة ثانية | Didn't get it? Send again |
| `auth_forgot_resent` | انرسل الرابط مرة ثانية | Link sent again |
| `auth_register_title` | سجّل عيادتك | Register your clinic |
| `auth_register_subtitle` | بعد موافقة الإدارة تدخل وتكمّل بيانات فرعك الأول وتنشره. | Once the admin team approves, log in to complete and publish your first branch. |
| `auth_clinic_name` | اسم العيادة | Clinic name |
| `auth_clinic_name_placeholder` | بالعربي أو بالإنجليزي | In Arabic or English |
| `auth_clinic_email` | إيميل العيادة | Clinic email |
| `auth_clinic_email_hint` | كل موظفين العيادة يدخلون بهذا الإيميل. | All clinic staff log in with this email. |
| `auth_register_button` | أرسل طلب التسجيل | Send registration request |
| `auth_have_account` | عندك حساب؟ | Have an account? |
| `auth_sign_in_link` | سجّل دخول | Log in |
| `auth_error_clinic_name_missing` | اكتب اسم العيادة | Enter the clinic name |
| `auth_error_email_invalid` | الإيميل مو صحيح، تأكد منه | That email isn't valid. Check it. |
| `auth_pending_title` | طلبك قيد المراجعة | Your request is under review |
| `auth_pending_body` | وصل طلب تسجيل عيادتك للإدارة. بعد الموافقة تقدر تدخل وتضيف بيانات الفرع. | Your clinic registration reached the admin team. After approval you can log in and add the branch details. |
| `auth_pending_status` | الحالة | Status |
| `auth_pending_clinic` | العيادة | Clinic |
| `auth_pending_badge` | بانتظار موافقة الإدارة | Waiting for admin approval |

## language (developer translation, 2)

| Key | Arabic | English |
|---|---|---|
| `language_arabic` | العربية | العربية |
| `language_english` | English | English |

## field (developer translation, 2)

| Key | Arabic | English |
|---|---|---|
| `field_optional` | (اختياري) | (optional) |
| `field_show_password` | إظهار كلمة المرور | Show password |

## publish (developer translation, 42)

| Key | Arabic | English |
|---|---|---|
| `publish_changes_title` | عندك تعديلات محفوظة ما انتشرت | You have saved changes that are not published |
| `publish_changes_body` | ما تطلع للمرضى إلا بعد «حدّث وانشر». | Patients see them only after “Update and publish”. |
| `publish_changes_action` | حدّث وانشر | Update and publish |
| `publish_review_title` | الفرع عند الإدارة للمراجعة | The branch is with the admin for review |
| `publish_review_body` | افتح «ملف العيادة» عشان تشوف حالته. | Open “Clinic profile” to see its status. |
| `publish_review_action` | ملف العيادة | Clinic profile |
| `publish_approved_title` | وافقت الإدارة على الفرع | The admin approved the branch |
| `publish_approved_body` | ما يطلع للمرضى إلا بعد «نشر». | Patients see it only after “Publish”. |
| `publish_approved_action` | نشر | Publish |
| `publish_rejected_title` | رفضت الإدارة طلب الفرع | The admin rejected the branch request |
| `publish_rejected_body` | عدّل حسب سبب الرفض وأرسله مرة ثانية. | Edit it as the reason says and send it again. |
| `publish_rejected_action` | شوف السبب | See the reason |
| `publish_draft_title` | فرع جديد ما انرسل للمراجعة | New branch not sent for review |
| `publish_draft_body` | كمّل بياناته وأطباءه، وبعدها «إرسال للمراجعة». | Finish its details and doctors, then “Send for review”. |
| `publish_draft_action` | كمّل | Continue |
| `publish_frozen_title` | الفرع مجمّد | The branch is frozen |
| `publish_frozen_body` | ما في حجز جديد. المواعيد المحجوزة تكمل عادي. | No new bookings. Booked appointments go ahead as normal. |
| `publish_frozen_action` | طلب فك التجميد | Request unfreeze |
| `publish_unfreeze_pending_title` | طلب فك التجميد قيد المراجعة | Unfreeze request under review |
| `publish_unfreeze_pending_body` | الفرع يبقى مجمّد لين توافق الإدارة. | The branch stays frozen until the admin approves. |
| `publish_unfreeze_pending_action` | إلغاء الطلب | Cancel request |
| `publish_unfreeze_rejected_title` | رفضت الإدارة طلب فك التجميد | The admin rejected the unfreeze request |
| `publish_unfreeze_rejected_body` | الفرع باقي مجمّد. تقدرون تقدمون طلب جديد. | The branch is still frozen. You can send a new request. |
| `publish_unfreeze_rejected_action` | طلب جديد | New request |
| `publish_delete_pending_title` | طلب حذف الفرع عند الإدارة | Branch deletion request is with the admin |
| `publish_delete_pending_body` | الفرع يشتغل عادي لين توافق الإدارة. | The branch works as normal until the admin approves. |
| `publish_delete_pending_action` | الإعدادات | Settings |
| `publish_delete_approved_title` | وافقت الإدارة على حذف الفرع | The admin approved deleting the branch |
| `publish_delete_approved_body` | ما في حجز جديد. المواعيد المحجوزة تكمل لين آخر موعد. | No new bookings. Booked appointments go ahead until the last one. |
| `publish_delete_approved_action` | التفاصيل | Details |
| `publish_deleted_title` | الفرع محذوف | The branch is deleted |
| `publish_deleted_body` | باقي {days} يوم تقدرون تطلبون فيها استرجاعه. | Days left to request its restore: {days}. |
| `publish_deleted_action` | طلب استرجاع | Request restore |
| `publish_restore_pending_body` | طلب الاسترجاع قيد المراجعة. نبلغكم أول ما ترد الإدارة. | Your restore request is under review. We'll let you know as soon as the admin replies. |
| `publish_restore_pending_action` | إلغاء الطلب | Cancel request |
| `publish_restore_rejected_body` | رفضت الإدارة طلب الاسترجاع. تقدرون تقدمون طلب جديد. | The admin declined the restore request. You can send a new one. |
| `publish_restore_rejected_action` | طلب جديد | New request |
| `publish_done` | انتشر الفرع، والتعديلات طلعت للمرضى. | Branch published. Your changes are live for patients. |
| `publish_unfreeze_sent` | انرسل طلب فك التجميد للإدارة | Unfreeze request sent to the admin |
| `publish_unfreeze_cancelled` | انلغى طلب فك التجميد | Unfreeze request cancelled |
| `publish_restore_sent` | انرسل طلب الاسترجاع للإدارة | Restore request sent to the admin |
| `publish_restore_cancelled` | انلغى طلب الاسترجاع | Restore request cancelled |

## branch (developer translation, 15)

| Key | Arabic | English |
|---|---|---|
| `branch_picker_title` | الفرع | Branch |
| `branch_picker_subtitle` | المواعيد والإشعارات والنشر تتغيّر حسب الفرع اللي تختاره. | Appointments, notifications and publishing follow the branch you choose. |
| `branch_status_published` | منشور | Published |
| `branch_status_published_unread` | منشور، {count} إشعار جديد | Published, {count} new notifications |
| `branch_status_review` | عند الإدارة للمراجعة، ما يطلع للمرضى | With the admin for review, hidden from patients |
| `branch_status_approved` | وافقت الإدارة، ينتظر النشر | Approved by the admin, waiting to be published |
| `branch_status_rejected` | مرفوض، يحتاج تعديل | Declined, needs changes |
| `branch_status_draft` | فرع جديد، ما انرسل للمراجعة | New branch, not sent for review |
| `branch_status_frozen` | مجمّد | Frozen |
| `branch_status_unfreeze_pending` | مجمّد · طلب فك التجميد قيد المراجعة | Frozen · unfreeze request under review |
| `branch_status_unfreeze_rejected` | مجمّد · رفضت الإدارة طلب فك التجميد | Frozen · the admin declined the unfreeze request |
| `branch_status_deleted` | محذوف · باقي {days} يوم للاسترجاع | Deleted · {days} days left to restore |
| `branch_add` | إضافة فرع جديد | Add a new branch |
| `branch_new_title` | فرع جديد | New branch |
| `branch_switched` | صرت على {branch} | Now on {branch} |

## week (developer translation, 10)

| Key | Arabic | English |
|---|---|---|
| `week_times_works` | يداوم {day} | Works on {day} |
| `week_times_off` | ما يداوم | Day off |
| `week_times_none` | ما في أوقات بهاليوم | No times on this day |
| `week_times_count.one` | وقت واحد | 1 time |
| `week_times_count.two` | وقتين | (Arabic-only plural form) |
| `week_times_count.few` | {} أوقات | (Arabic-only plural form) |
| `week_times_count.many` | {} وقت | (Arabic-only plural form) |
| `week_times_count.other` | {} وقت | {} times |
| `week_times_delete` | حذف الوقت | Delete time |
| `week_times_add` | + إضافة وقت | + Add time |

## day (developer translation, 17)

| Key | Arabic | English |
|---|---|---|
| `day_progress_label` | تقدّم اليوم | Today's progress |
| `day_progress_ring` | خلصت {done} من {total} | {done} of {total} done |
| `day_progress_left.one` | باقي مهمة وحدة | 1 task left |
| `day_progress_left.two` | باقي مهمتين | (Arabic-only plural form) |
| `day_progress_left.other` | باقي {} مهام | {} tasks left |
| `day_progress_all_done` | خلّصت كل اللي فات وقته | Everything due so far is done |
| `day_progress_attendance_part.one` | حضور موعد | 1 attendance check |
| `day_progress_attendance_part.two` | حضور موعدين | (Arabic-only plural form) |
| `day_progress_attendance_part.other` | حضور {} مواعيد | {} attendance checks |
| `day_progress_emergency_part.one` | طلب طوارئ | 1 emergency request |
| `day_progress_emergency_part.two` | طلبين طوارئ | (Arabic-only plural form) |
| `day_progress_emergency_part.other` | {} طلبات طوارئ | {} emergency requests |
| `day_progress_and` | {first} و{second} | {first} and {second} |
| `day_progress_waiting` | {tasks} تنتظرك. | {tasks} waiting for you. |
| `day_progress_attendance` | الحضور | Attendance |
| `day_progress_emergency` | الطوارئ | Emergencies |
| `day_progress_continue` | كمّل | Continue |

## notif (developer translation, 36)

| Key | Arabic | English |
|---|---|---|
| `notif_tabs_label` | نوع الإشعارات | Notification type |
| `notif_tab_appointments` | مواعيد | Appointments |
| `notif_tab_other` | أخرى | Other |
| `notif_appointments_caption` | الحجوزات الجديدة من برنامج المرضى، لهذا الفرع فقط. | New bookings from the patient app, for this branch only. |
| `notif_holder` | صاحب الحساب: {name} ({relation})، {phone} | Account holder: {name} ({relation}), {phone} |
| `notif_appointment_line` | موعد #{number}، {date}، {time} | Appointment #{number}, {date}, {time} |
| `notif_doctor_line` | د. {doctor}، {speciality} | Dr {doctor}, {speciality} |
| `notif_unread` | غير مقروء | Unread |
| `notif_group_today` | اليوم | Today |
| `notif_group_admin` | من الإدارة | From the admin |
| `notif_emergency_title` | طلب طوارئ جديد #{number} | New emergency request #{number} |
| `notif_emergency_body` | {patient} متوجّه للفرع الحين. | {patient} is on the way to the branch now. |
| `notif_cancelled_title` | ألغى المريض موعده #{number} | Patient cancelled appointment #{number} |
| `notif_cancelled_body` | {patient} ألغى، {date}، {time}. الوقت رجع متاح. | {patient} cancelled, {date}, {time}. The time is free again. |
| `notif_account_deleted_title` | حذف صاحب حساب حسابه | An account holder deleted their account |
| `notif_account_deleted_body` | انلغى موعد #{number} تلقائيًا، {date}، {time}. | Appointment #{number} was cancelled automatically, {date}, {time}. |
| `notif_emergency_off_title` | أوقفت الإدارة طوارئ ٢٤/٧ | The admin turned off 24/7 emergency |
| `notif_emergency_off_body` | الخدمة ما تطلع للمرضى لين تفعّلها الإدارة مرة ثانية. | Patients won't see the service until the admin turns it back on. |
| `notif_insurance_title` | تحدّثت شركات التأمين المقبولة | Accepted insurance companies updated |
| `notif_insurance_body` | الإدارة أضافت شركة للفرع، والتغيير طالع للمرضى. | The admin added a company to the branch, and patients can see the change. |
| `notif_ad_title` | انحجز طلب الإعلان | Your ad request is booked |
| `notif_ad_body` | من {from} إلى {to}. | From {from} to {to}. |
| `notif_empty` | ما في إشعارات | No notifications |
| `notif_device_off_title` | إشعارات الجهاز مقفلة | Device notifications are off |
| `notif_device_off_body` | ما يوصلك تنبيه برا البرنامج للمواعيد الجديدة والإلغاء والطوارئ. الإشعارات هني تطلع عادي. | You won't get alerts outside the app for new bookings, cancellations and emergencies. Notifications still show here. |
| `notif_device_off_action` | افتح إعدادات الجهاز | Open device settings |
| `notif_device_on_from_settings` | التنبيهات صارت شغالة من إعدادات الجهاز | Alerts are on from your device settings |
| `notif_permission_title` | خلّ التنبيهات توصلك | Get alerts as they happen |
| `notif_permission_lead` | عشان نبلغك حتى لو البرنامج مسكّر: | So we can tell you even when the app is closed: |
| `notif_permission_booking` | موعد جديد انحجز من برنامج المرضى | A new booking from the patient app |
| `notif_permission_cancel` | مريض ألغى موعده | A patient cancelled their appointment |
| `notif_permission_emergency` | طلب طوارئ جديد | A new emergency request |
| `notif_permission_allow` | متابعة | Continue |
| `notif_permission_later` | مو الحين | Not now |
| `notif_permission_footnote` | بعدها الجهاز بيسألك. تقدر تغيّرها بعدين من إعدادات الجهاز. | Your device will ask next. You can change this later in your device settings. |
| `notif_permission_on` | التنبيهات شغالة | Alerts are on |

## today (canvas, 38)

| Key | Arabic | English |
|---|---|---|
| `today_summary_label` | ملخص اليوم | Today's summary |
| `today_count_booked` | موعد اليوم | Appointments |
| `today_count_attendance` | تحتاج حضور | Need attendance |
| `today_count_emergencies` | طوارئ جديدة | New emergencies |
| `today_cancelled` | ملغية اليوم | Cancelled today |
| `today_closed` | مسكّرة اليوم | Closed today |
| `today_emergencies_all` | كل الطلبات | All requests |
| `today_emergency_meta` | طلب #{number}، {time} | Request #{number}, {time} |
| `today_emergency_arrived` | وصل | Arrived |
| `today_emergency_not_arrived` | ما وصل | Did not arrive |
| `today_emergency_marked_arrived` | تم تسجيل وصول {name} | Marked {name} as arrived |
| `today_emergency_marked_not_arrived` | تم تسجيل عدم وصول {name} | Marked {name} as not arrived |
| `today_list_title` | مواعيد اليوم | Today's appointments |
| `today_now` | الآن، {time} | Now, {time} |
| `today_now_label` | الوقت الحالي | Current time |
| `today_next` | الجاي {time} · {name} · بعد {wait} | Next {time} · {name} · in {wait} |
| `today_wait_hours.one` | ساعة | 1 hour |
| `today_wait_hours.two` | ساعتين | (Arabic-only plural form) |
| `today_wait_hours.few` | {} ساعات | (Arabic-only plural form) |
| `today_wait_hours.many` | {} ساعة | (Arabic-only plural form) |
| `today_wait_hours.other` | {} ساعة | {} hours |
| `today_wait_minutes.one` | دقيقة | 1 minute |
| `today_wait_minutes.two` | دقيقتين | (Arabic-only plural form) |
| `today_wait_minutes.few` | {} دقائق | (Arabic-only plural form) |
| `today_wait_minutes.many` | {} دقيقة | (Arabic-only plural form) |
| `today_wait_minutes.other` | {} دقيقة | {} minutes |
| `today_wait_both` | {hours} و{minutes} | {hours} {minutes} |
| `today_none_left` | ما بقى مواعيد اليوم. | No more appointments today. |
| `today_empty_title` | ما في مواعيد اليوم | No appointments today |
| `today_empty_body` | أي حجز جديد من برنامج المرضى أو بالتلفون يطلع هني على طول. | New bookings from the patient app or by phone show here straight away. |
| `today_empty_action` | افتح الجدول | Open the schedule |
| `today_branch_unpublished` | المواعيد تبدأ بعد نشر الفرع. | Appointments start once the branch is published. |
| `today_branch_draft` | المواعيد تبدأ بعد الإرسال والموافقة والنشر. | Appointments start after sending, approval and publishing. |
| `today_branch_deleted` | الفرع محذوف، فما في مواعيد. | The branch is deleted, so there are no appointments. |
| `today_branch_frozen` | الحجز الجديد موقوف. المواعيد المحجوزة تكمل عادي. | New bookings are paused. Booked appointments go ahead as normal. |
| `today_loading` | جاري تحميل مواعيد اليوم | Loading today's appointments |
| `today_marked_attended` | تم تسجيل حضور {name} | Marked {name} as attended |
| `today_marked_not_attended` | تم تسجيل عدم حضور {name} | Marked {name} as did not attend |

## appt (developer translation, 26)

| Key | Arabic | English |
|---|---|---|
| `appt_status_confirmed` | مؤكد | Confirmed |
| `appt_status_due` | تحتاج حضور | Needs attendance |
| `appt_status_attended` | تم الحضور | Attended |
| `appt_status_not_attended` | لم يتم الحضور | Did not attend |
| `appt_status_cancelled` | ملغي | Cancelled |
| `appt_mark_attended` | تم الحضور | Attended |
| `appt_mark_not_attended` | لم يتم الحضور | Did not attend |
| `appt_doctor_line` | د. {doctor}، {speciality} | Dr {doctor}, {speciality} |
| `appt_phone_booking` | حجز بالتلفون | Phone booking |
| `appt_row_label` | {time}، {name}، {doctor}، {status} | {time}, {name}, {doctor}, {status} |
| `appt_number` | موعد #{number} | Appointment #{number} |
| `appt_dependant` | تابع لصاحب الحساب: {holder} ({relation}) | Family member of account holder: {holder} ({relation}) |
| `appt_birth_date` | تاريخ الميلاد | Date of birth |
| `appt_contact` | رقم التواصل | Contact number |
| `appt_contact_note` | رقم صاحب الحساب | Account holder's number |
| `appt_phone` | رقم التلفون | Phone number |
| `appt_medical_title` | الملف الطبي | Medical file |
| `appt_medical_note` | يطلع لعيادتكم بس | Only your clinic sees this |
| `appt_answer_yes` | نعم | Yes |
| `appt_answer_no` | لا | No |
| `appt_report_note` | {kind}، رُفع مع الحجز | {kind}, uploaded with the booking |
| `appt_cancel` | إلغاء الموعد | Cancel appointment |
| `appt_phone_note` | المرضى يشوفون هالوقت «محجوز». إذا فتحته يرجع متاح على طول، وما يوصل للمتصل أي إشعار، فتواصل معه بنفسك. | Patients see this time as booked. If you open it, it becomes available straight away and the caller gets no notification, so contact them yourself. |
| `appt_open_slot` | فتح الوقت | Open the time |
| `appt_slot_opened` | انفتح الوقت ورجع متاح | Time opened and available again |
| `appt_when` | {date}، {time} | {date}, {time} |

## cancel (developer translation, 9)

| Key | Arabic | English |
|---|---|---|
| `cancel_when` | {name}، {when} | {name}, {when} |
| `cancel_reason_reaches` | السبب يوصل لصاحب الحساب في برنامج المرضى. | The account holder sees the reason in the patient app. |
| `cancel_time_frees` | الوقت يرجع متاح للحجز فورًا. | The time becomes available to book straight away. |
| `cancel_kept_red` | الموعد يبقى في سجلكم باسم المريض وبخط أحمر. | The appointment stays in your records under the patient's name, in red. |
| `cancel_reason_label` | سبب الإلغاء | Reason for cancelling |
| `cancel_reason_placeholder` | مثلاً: الطبيب عنده ظرف طارئ | For example: the doctor has an emergency |
| `cancel_reason_missing` | اكتب السبب. يوصل للمريض. | Write the reason. The patient will see it. |
| `cancel_back` | رجوع بدون إلغاء | Go back without cancelling |
| `cancel_done` | انلغى الموعد ووصل السبب للمريض | Appointment cancelled and the reason sent to the patient |

## attendance (developer translation, 9)

| Key | Arabic | English |
|---|---|---|
| `attendance_title` | الحضور | Attendance |
| `attendance_subtitle` | اليوم، {date} | Today, {date} |
| `attendance_tab_pending` | تحتاج تحديد | To mark |
| `attendance_tab_all` | كل مواعيد اليوم | All today's appointments |
| `attendance_tabs_label` | مواعيد الحضور | Attendance appointments |
| `attendance_done_title` | حددت حضور كل المواعيد اللي فات وقتها | You've marked attendance for every appointment that has started |
| `attendance_done_body` | المواعيد الجاية تطلع هني بعد ما يبدأ وقتها. | Coming appointments show here once their time starts. |
| `attendance_opens_at` | تحديد الحضور يتفعل الساعة {time} | Attendance opens at {time} |
| `attendance_footer` | تحديد الحضور يتفعل بعد بداية وقت الموعد. «تراجع» يرجّع الموعد «مؤكد». | Attendance opens once the appointment starts. "Undo" returns it to Confirmed. |

## sched (developer translation, 43)

| Key | Arabic | English |
|---|---|---|
| `sched_days_label` | الأيام | Days |
| `sched_today` | اليوم | Today |
| `sched_free_count` | {count} متاح | {count} open |
| `sched_full` | مليان | Full |
| `sched_other_date` | تاريخ ثاني | Other date |
| `sched_other_date_label` | اختيار تاريخ ثاني، لين ٩٠ يوم | Choose another date, up to 90 days |
| `sched_doctor` | الطبيب | Doctor |
| `sched_doctor_name` | د. {name} | Dr {name} |
| `sched_change` | تغيير | Change |
| `sched_day_today` | {date} · اليوم | {date} · Today |
| `sched_day_summary` | {times}، {free} متاح | {times}, {free} open |
| `sched_all_booked` | كل الأوقات محجوزة | All times are booked |
| `sched_off_title` | الطبيب ما يداوم بهاليوم | The doctor does not work on this day |
| `sched_leave_title` | الطبيب في إجازة بهاليوم | The doctor is on leave on this day |
| `sched_off_text` | اختار يوم ثاني أو طبيب ثاني. | Choose another day or another doctor. |
| `sched_day_label` | أوقات {date} | Times on {date} |
| `sched_slot_free` | متاح | Open |
| `sched_slot_past` | فات | Past |
| `sched_slot_closed` | مسكّر | Closed |
| `sched_slot_app` | من البرنامج | From the app |
| `sched_slot_phone` | بالتلفون | By phone |
| `sched_slot_label` | {time}، {state} | {time}, {state} |
| `sched_legend_free` | متاح، اضغطه للحجز بالتلفون | Open, tap to book by phone |
| `sched_error_title` | ما قدرنا نحمّل الجدول | We couldn't load the schedule |
| `sched_error_text` | صار خلل من عندنا، مو من جهازك. حاول بعد شوي. | Something went wrong on our side, not on your device. Try again shortly. |
| `sched_branch_unpublished` | الجدول يتفعل بعد نشر الفرع | The schedule starts once the branch is published |
| `sched_branch_review` | عند الإدارة للمراجعة. | With the admin for review. |
| `sched_branch_approved` | وافقت الإدارة، ينتظر النشر. | Approved by the admin, waiting to be published. |
| `sched_branch_rejected` | مرفوض، يحتاج تعديل. | Rejected, needs changes. |
| `sched_branch_draft` | فرع جديد، ما انرسل للمراجعة. | New branch, not sent for review. |
| `sched_branch_deleted_title` | الفرع محذوف | The branch is deleted |
| `sched_branch_deleted_text` | تقدرون تطلبون استرجاعه خلال المهلة. | You can ask to restore it within the grace period. |
| `sched_branch_frozen_title` | الحجز الجديد موقوف | New bookings are paused |
| `sched_branch_frozen_text` | الفرع مجمّد بموافقة الإدارة. | The branch is frozen with the admin's approval. |
| `sched_no_times_title` | الأطباء ما عندهم أوقات للحين | The doctors have no times yet |
| `sched_no_times_text` | أضف أوقات المواعيد من «المزيد». | Add appointment times from “More”. |
| `sched_no_doctors` | ما في أطباء في هالفرع | There are no doctors in this branch |
| `sched_loading` | جاري تحميل الجدول | Loading the schedule |
| `sched_times.one` | وقت واحد | {} time |
| `sched_times.two` | وقتين | (Arabic-only plural form) |
| `sched_times.few` | {} أوقات | (Arabic-only plural form) |
| `sched_times.many` | {} وقت | (Arabic-only plural form) |
| `sched_times.other` | {} وقت | {} times |

## doctor (developer translation, 49)

| Key | Arabic | English |
|---|---|---|
| `doctor_picker_title` | اختار الطبيب | Choose a doctor |
| `doctor_picker_search` | ابحث عن طبيب | Search for a doctor |
| `doctor_picker_placeholder` | اكتب اسم الطبيب بالعربي أو بالإنجليزي | Type the doctor's name in Arabic or English |
| `doctor_picker_list` | أطباء الفرع | The branch's doctors |
| `doctor_picker_no_match` | ما في طبيب بهالاسم | No doctor has this name |
| `doctor_picker_note` | الطبيب اللي بأكثر من تخصص يطلع مرة وحدة، وأوقاته نفسها في كل تخصصاته. | A doctor with more than one speciality is listed once, with the same times in each. |
| `doctor_form_new_title` | طبيب جديد | New doctor |
| `doctor_form_edit_title` | تعديل: د. {name} | Edit: Dr {name} |
| `doctor_form_photo` | الصورة | Photo |
| `doctor_form_photo_upload` | رفع صورة | Upload photo |
| `doctor_form_photo_hint` | اختيارية. مربعة، ٨٠٠×٨٠٠ على الأقل. | Optional. Square, at least 800 × 800. |
| `doctor_form_identity` | بيانات الطبيب | Doctor's details |
| `doctor_form_name_ar` | الاسم الكامل (عربي) | Full name (Arabic) |
| `doctor_form_name_ar_hint` | «د.» تنضاف تلقائيًا قبل الاسم. | “Dr” is added before the name automatically. |
| `doctor_form_name_en` | الاسم بالإنجليزي | Name in English |
| `doctor_form_name_en_hint` | يطلع بس للي يستخدمون البرنامج بالإنجليزي. | Shown only to people using the app in English. |
| `doctor_form_title_ar` | المسمى (عربي) | Title (Arabic) |
| `doctor_form_title_en` | المسمى (إنجليزي) | Title (English) |
| `doctor_form_title_hint` | العيادة تكتب المسمى بيدها، بالعربي والإنجليزي. | The clinic writes the title itself, in Arabic and English. |
| `doctor_form_gender` | الجنس | Gender |
| `doctor_form_services` | خدمات الطبيب | Doctor's services |
| `doctor_form_services_sub` | اختار خدماته تحت كل تخصص هو فيه. | Choose their services under each speciality they are in. |
| `doctor_form_in` | في «{name}» | In “{name}” |
| `doctor_form_bio` | عرّف بنفسك | About the doctor |
| `doctor_form_bio_ar` | بالعربي | In Arabic |
| `doctor_form_bio_en` | بالإنجليزي | In English |
| `doctor_form_bio_note` | ما في ترجمة تلقائية: المريض بالعربي يشوف النص العربي، وبالإنجليزي يشوف الإنجليزي. | There is no automatic translation: patients using Arabic see the Arabic text, and patients using English see the English. |
| `doctor_form_instagram` | رابط انستقرام | Instagram link |
| `doctor_form_instagram_hint` | إذا تركته فاضي، ما يطلع للمريض. | If you leave it empty, patients don't see it. |
| `doctor_form_certs` | الشهادات | Certificates |
| `doctor_form_certs_sub` | اسم كل شهادة بالعربي والإنجليزي، بدون رفع ملف. | Each certificate's name in Arabic and English, with no file upload. |
| `doctor_form_cert_delete` | حذف الشهادة | Delete certificate |
| `doctor_form_cert_ar` | اسم الشهادة بالعربي | Certificate name in Arabic |
| `doctor_form_cert_en` | اسم الشهادة بالإنجليزي | Certificate name in English |
| `doctor_form_cert_add` | إضافة | Add |
| `doctor_form_cert_remove` | حذف | Delete |
| `doctor_form_cert_new` | + إضافة شهادة | + Add certificate |
| `doctor_form_cert_missing_en` | اكتب الاسم بالإنجليزي، أو احذف هالشهادة. | Write the English name, or delete this certificate. |
| `doctor_form_cert_missing_ar` | اكتب الاسم بالعربي، أو احذف هالشهادة. | Write the Arabic name, or delete this certificate. |
| `doctor_form_times` | أوقات المواعيد | Appointment times |
| `doctor_form_times_sub` | اكتب كل وقت موعد بيدك لكل يوم. تقدر تعدلها بعدين من «أوقات المواعيد». | Enter each appointment time by hand for each day. You can change them later in “Appointment times”. |
| `doctor_form_copy_sunday` | نسخ أوقات الأحد لكل الأيام | Copy Sunday's times to every day |
| `doctor_form_save` | حفظ | Save |
| `doctor_form_blocked_cert_en` | ما ينحفظ: الشهادة {n} ناقصة اسمها بالإنجليزي. | Can't save: certificate {n} is missing its English name. |
| `doctor_form_blocked_cert_ar` | ما ينحفظ: الشهادة {n} ناقصة اسمها بالعربي. | Can't save: certificate {n} is missing its Arabic name. |
| `doctor_form_blocked_fields` | ما ينحفظ: في خانات مطلوبة فاضية. | Can't save: some required fields are empty. |
| `doctor_form_required` | هالخانة مطلوبة | This field is required |
| `doctor_form_gender_missing` | اختار الجنس | Choose the gender |
| `doctor_form_photo_unavailable` | رفع الصورة مو متاح للحين. | Photo upload isn't available yet. |

## phone (developer translation, 21)

| Key | Arabic | English |
|---|---|---|
| `phone_title` | حجز بالتلفون | Phone booking |
| `phone_subtitle` | {doctor} · {date} · {time} | {doctor} · {date} · {time} |
| `phone_speciality` | التخصص | Speciality |
| `phone_name` | اسم المريض | Patient's name |
| `phone_name_placeholder` | مثلاً: فاطمة أحمد | e.g. Fatima Ahmad |
| `phone_birth_date` | تاريخ الميلاد | Date of birth |
| `phone_day` | اليوم | Day |
| `phone_month` | الشهر | Month |
| `phone_year` | السنة | Year |
| `phone_number` | رقم التلفون | Phone number |
| `phone_book` | احجز الوقت | Book the time |
| `phone_close` | تسكير الوقت بدون حجز | Close the time without a booking |
| `phone_required` | هالخانة مطلوبة | This field is required |
| `phone_pick_day` | اختار اليوم | Choose the day |
| `phone_pick_month` | اختار الشهر | Choose the month |
| `phone_pick_year` | اختار السنة | Choose the year |
| `phone_date_invalid` | التاريخ غلط. تأكد من اليوم والشهر. | This date is wrong. Check the day and the month. |
| `phone_date_future` | تاريخ الميلاد ما يكون بعد اليوم | The date of birth cannot be after today |
| `phone_number_length` | الرقم لازم ٨ أرقام | The number must be 8 digits |
| `phone_booked` | انحجز {time} لـ {name} | {time} booked for {name} |
| `phone_closed` | انسكّر {time} بدون حجز | {time} closed without a booking |

## closed (developer translation, 2)

| Key | Arabic | English |
|---|---|---|
| `closed_title` | وقت مسكّر | Closed time |
| `closed_note` | هالوقت مسكّر بدون حجز، والمرضى يشوفونه «محجوز». فتحه يرجّعه متاح للحجز على طول. | This time is closed without a booking, and patients see it as “Booked”. Opening it makes it bookable again at once. |

## taken (developer translation, 4)

| Key | Arabic | English |
|---|---|---|
| `taken_title` | هالوقت انحجز قبل شوي | This time was just booked |
| `taken_body` | {time} مع {doctor} انحجز من جهاز ثاني أو من برنامج المرضى، فحجز التلفون ما انحفظ. اسم المتصل ورقمه باقيين، اختار وقت ثاني. | {time} with {doctor} was booked from another device or the patient app, so the phone booking was not saved. The caller's name and number are kept; choose another time. |
| `taken_pick_other` | اختار وقت ثاني | Choose another time |
| `taken_cancel` | إلغاء | Cancel |

## emerg (developer translation, 22)

| Key | Arabic | English |
|---|---|---|
| `emerg_service` | خدمة الطوارئ | Emergency service |
| `emerg_title` | طوارئ ٢٤/٧ | Emergency 24/7 |
| `emerg_on` | مفعّلة: تطلع للمرضى | On: patients see it |
| `emerg_off` | موقوفة: ما تطلع للمرضى | Off: patients don’t see it |
| `emerg_on_pending` | مفعّلة، وتطلع للمرضى بعد النشر | On, patients see it after publishing |
| `emerg_off_pending` | موقوفة، وتختفي عن المرضى بعد النشر | Off, hidden from patients after publishing |
| `emerg_note` | المريض يعلن بضغطة وحدة إنه متوجّه للفرع، بدون طبيب ولا وقت. لما يوصل اختار «وصل» أو «ما وصل». | The patient books with one tap, with no time or doctor, and goes to the clinic. When they come, choose “Arrived” or “Did not arrive”. |
| `emerg_requests_title` | طلبات اليوم | Today’s requests |
| `emerg_summary` | {requests}، {new} جديد | {requests}, {new} new |
| `emerg_status_new` | جديد | New |
| `emerg_status_arrived` | وصل | Arrived |
| `emerg_status_not_arrived` | ما وصل | Did not arrive |
| `emerg_marked_arrived` | تم تسجيل وصول {name}، وتحدّثت بطاقته عند المريض | {name} marked as arrived. Their card is updated for the patient |
| `emerg_empty` | ما في طلبات طوارئ اليوم | No emergency requests today |
| `emerg_empty_off` | الخدمة موقوفة، فالمرضى ما يقدرون يرسلون طلبات لهذا الفرع. شغّلها وانشر عشان تطلع لهم. | The service is off, so patients can’t send requests to this branch. Turn it on and publish so they see it. |
| `emerg_past_note` | طلبات الأيام اللي قبل في موقع العيادات. | Requests from earlier days are on the clinic website. |
| `emerg_requests.zero` | {} طلب | (Arabic-only plural form) |
| `emerg_requests.one` | {} طلب | {} request |
| `emerg_requests.two` | {} طلب | (Arabic-only plural form) |
| `emerg_requests.few` | {} طلب | (Arabic-only plural form) |
| `emerg_requests.many` | {} طلب | (Arabic-only plural form) |
| `emerg_requests.other` | {} طلب | {} requests |

## more (canvas, 13)

| Key | Arabic | English |
|---|---|---|
| `more_subtitle` | الصفحات اللي ما تنفتح كل يوم. | Pages you don’t open every day. |
| `more_attendance_desc` | تحتاج تحديد الحضور، وكل مواعيد اليوم | Needs attendance marked, and all of today |
| `more_patients_desc` | كل اللي حجزوا في الفرع | Everyone who booked at the branch |
| `more_all_desc` | جدول المواعيد كامل، يوم أو من – إلى | The full schedule, one day or from – to |
| `more_doctors_title` | التخصصات والأطباء | Specialities & doctors |
| `more_doctors_desc` | التخصصات وخدماتها والأطباء | Specialities, their services and doctors |
| `more_times_title` | أوقات المواعيد | Appointment times |
| `more_times_desc` | أوقات كل طبيب وإجازاته | Each doctor’s times and leave |
| `more_profile_desc` | الاسم والعنوان وأوقات العمل والصور | Name, address, opening hours and photos |
| `more_offers_title` | العروض | Offers |
| `more_offers_desc` | العروض و«اطلب إعلان» | Offers and “Request an ad” |
| `more_settings_desc` | التجميد والحذف | Freeze and delete |
| `more_sign_out` | تسجيل الخروج | Log out |

## gender (developer translation, 2)

| Key | Arabic | English |
|---|---|---|
| `gender_male` | ذكر | Male |
| `gender_female` | أنثى | Female |

## patients (developer translation, 19)

| Key | Arabic | English |
|---|---|---|
| `patients_title` | المرضى | Patients |
| `patients_search_placeholder` | ابحث باسم المريض أو رقم التلفون | Search by patient name or phone number |
| `patients_search_clear` | مسح البحث | Clear search |
| `patients_sorted` | مرتبين بالاسم | Sorted by name |
| `patients_list_label` | قائمة المرضى | Patients list |
| `patients_bookings` | عدد المواعيد: {count} | Appointments: {count} |
| `patients_last` | آخر موعد: {date} · {time} | Last appointment: {date} · {time} |
| `patients_dependant_male` | تابع لـ {holder} ({relation}) | Dependant of {holder} ({relation}) |
| `patients_dependant_female` | تابعة لـ {holder} ({relation}) | Dependant of {holder} ({relation}) |
| `patients_no_match_title` | ما في مريض بهالاسم أو الرقم | No patient with this name or number |
| `patients_no_match_text` | تأكد من الكتابة، أو ابحث برقم صاحب الحساب. | Check the spelling, or search by the account holder’s number. |
| `patients_empty_title` | ما في مرضى للحين | No patients yet |
| `patients_empty_text` | أول ما يحجز مريض من برنامج المرضى بيطلع هني. | As soon as a patient books from the patient app, they appear here. |
| `patients_count.zero` | ما في مرضى | (Arabic-only plural form) |
| `patients_count.one` | مريض واحد | {} patient |
| `patients_count.two` | مريضين | (Arabic-only plural form) |
| `patients_count.few` | {} مرضى | (Arabic-only plural form) |
| `patients_count.many` | {} مريض | (Arabic-only plural form) |
| `patients_count.other` | {} مريض | {} patients |

## all (developer translation, 42)

| Key | Arabic | English |
|---|---|---|
| `all_period_label` | الفترة | Period |
| `all_period_day` | يوم واحد | One day |
| `all_period_range` | من – إلى | From – to |
| `all_speciality` | التخصص | Speciality |
| `all_speciality_all` | كل التخصصات | All specialities |
| `all_doctor` | الطبيب | Doctor |
| `all_doctor_all` | كل الأطباء | All doctors |
| `all_today` | اليوم | Today |
| `all_prev_day` | اليوم اللي قبل | Previous day |
| `all_next_day` | اليوم اللي بعد | Next day |
| `all_summary_day` | {bookings} · الملغية ما تنحسب | {bookings} · Cancelled are not counted |
| `all_summary_range` | {bookings} في {days} · الملغية ما تنحسب | {bookings} in {days} · Cancelled are not counted |
| `all_closed_link` | الأوقات المسكّرة ({count}) | Closed times ({count}) |
| `all_closed_title` | الأوقات المسكّرة | Closed times |
| `all_legend_phone` | محجوز عندنا | Booked by us |
| `all_legend_no_time` | ما عنده وقت | No time |
| `all_table_label` | جدول مواعيد اليوم، اسحب يمين ويسار لباقي الأطباء | Today’s appointments table, swipe sideways for the other doctors |
| `all_cancelled_cell` | {name} · ملغي | {name} · Cancelled |
| `all_from` | من | From |
| `all_to` | إلى | To |
| `all_range_error` | لازم يكون بعد «من» | Must be after “From” |
| `all_invalid_title` | صحّح الفترة عشان تطلع المواعيد | Fix the period to see the appointments |
| `all_invalid_text` | تاريخ «إلى» لازم يكون نفس يوم «من» أو بعده. | The “To” date must be the same day as “From” or later. |
| `all_list_label` | قائمة المواعيد | Appointments list |
| `all_group_today` | {date} · اليوم | {date} · Today |
| `all_empty_day` | ما في مواعيد بهاليوم | No appointments on this day |
| `all_empty_range` | ما في مواعيد بهالفترة | No appointments in this period |
| `all_bookings.one` | حجز واحد | {} booking |
| `all_bookings.two` | حجزين | (Arabic-only plural form) |
| `all_bookings.few` | {} حجوزات | (Arabic-only plural form) |
| `all_bookings.many` | {} حجز | (Arabic-only plural form) |
| `all_bookings.other` | {} حجز | {} bookings |
| `all_days.one` | يوم واحد | {} day |
| `all_days.two` | يومين | (Arabic-only plural form) |
| `all_days.few` | {} أيام | (Arabic-only plural form) |
| `all_days.many` | {} يوم | (Arabic-only plural form) |
| `all_days.other` | {} يوم | {} days |
| `all_row_bookings.one` | حجز واحد | {} booking |
| `all_row_bookings.two` | {} حجز | (Arabic-only plural form) |
| `all_row_bookings.few` | {} حجز | (Arabic-only plural form) |
| `all_row_bookings.many` | {} حجز | (Arabic-only plural form) |
| `all_row_bookings.other` | {} حجز | {} bookings |

## doctors (developer translation, 93)

| Key | Arabic | English |
|---|---|---|
| `doctors_intro` | أضيفوا تخصصات العيادة، وجنب كل تخصص خدماته وأطباءه. أي إضافة أو تعديل يطلع للمرضى بعد «حدّث وانشر»، والحذف على طول. | Add the clinic's specialities, each with its services and doctors. Additions and edits reach patients after “Update and publish”; deletions apply at once. |
| `doctors_add_doctor` | + إضافة طبيب | + Add doctor |
| `doctors_add_speciality` | + إضافة تخصص | + Add speciality |
| `doctors_count.zero` | ما في أطباء | No doctors |
| `doctors_count.one` | طبيب واحد | {} doctor |
| `doctors_count.two` | طبيبين | (Arabic-only plural form) |
| `doctors_count.few` | {} أطباء | (Arabic-only plural form) |
| `doctors_count.many` | {} طبيب | (Arabic-only plural form) |
| `doctors_count.other` | {} طبيب | {} doctors |
| `doctors_services_count.zero` | ما في خدمات | No services |
| `doctors_services_count.one` | خدمة وحدة | {} service |
| `doctors_services_count.two` | خدمتين | (Arabic-only plural form) |
| `doctors_services_count.few` | {} خدمات | (Arabic-only plural form) |
| `doctors_services_count.many` | {} خدمة | (Arabic-only plural form) |
| `doctors_services_count.other` | {} خدمة | {} services |
| `doctors_summary` | {doctors} · {services} | {doctors} · {services} |
| `doctors_expand` | اعرض خدمات وأطباء {name} | Show the services and doctors of {name} |
| `doctors_services` | الخدمات | Services |
| `doctors_doctors` | الأطباء | Doctors |
| `doctors_add_service` | + إضافة خدمة | + Add service |
| `doctors_delete_service` | حذف الخدمة {name} | Delete the service {name} |
| `doctors_no_services` | ما في خدمات بهالتخصص للحين. | No services in this speciality yet. |
| `doctors_add_here` | + إضافة طبيب هني | + Add a doctor here |
| `doctors_no_doctors` | ما في أطباء بهالتخصص للحين. | No doctors in this speciality yet. |
| `doctors_edit` | تعديل | Edit |
| `doctors_unlink` | شيل من التخصص | Remove from speciality |
| `doctors_delete` | حذف | Delete |
| `doctors_only_speciality` | هذا تخصصه الوحيد. للشيل استخدم «حذف». | This is their only speciality. To remove them, use “Delete”. |
| `doctors_quoted` | «{name}» | “{name}” |
| `doctors_also_in` | كمان في {names} | Also in {names} |
| `doctors_meta` | {title} · {also} | {title} · {also} |
| `doctors_delete_speciality` | حذف التخصص | Delete speciality |
| `doctors_delete_speciality_locked` | انقل أطباءه أو شيلهم أول | Move or remove its doctors first |
| `doctors_empty_title` | ما في تخصصات للحين | No specialities yet |
| `doctors_empty_text` | ابدأ بـ«+ إضافة تخصص»، وبعدها أضف خدماته وأطباءه. | Start with “+ Add speciality”, then add its services and doctors. |
| `doctors_name_ar` | الاسم بالعربي | Name in Arabic |
| `doctors_name_en` | الاسم بالإنجليزي | Name in English |
| `doctors_name_repeat` | ما في أسماء جاهزة. إذا تكرر الاسم، يطلع مرتين. | There are no ready-made names. A repeated name shows twice. |
| `doctors_speciality_sheet_title` | إضافة تخصص | Add speciality |
| `doctors_service_sheet_title` | إضافة خدمة في «{name}» | Add a service to “{name}” |
| `doctors_add` | إضافة | Add |
| `doctors_delete_speciality_title` | حذف التخصص «{name}»؟ | Delete the speciality “{name}”? |
| `doctors_delete_speciality_effect` | تنحذف خدماته معه، والحذف يطلع للمرضى على طول. | Its services go with it, and patients see the change at once. |
| `doctors_toast_speciality_added` | انضاف التخصص «{name}» | Speciality “{name}” added |
| `doctors_toast_speciality_deleted` | انحذف التخصص «{name}» | Speciality “{name}” deleted |
| `doctors_toast_service_added` | انضافت الخدمة «{name}» | Service “{name}” added |
| `doctors_toast_service_deleted` | انحذفت الخدمة «{name}» | Service “{name}” deleted |
| `doctors_toast_unlinked` | انشال د. {doctor} من «{speciality}» | Dr {doctor} removed from “{speciality}” |
| `doctors_toast_linked` | انضاف د. {doctor} لـ«{speciality}» | Dr {doctor} added to “{speciality}” |
| `doctors_toast_saved` | انحفظ ملف د. {doctor} | Dr {doctor}'s profile saved |
| `doctors_toast_deleted` | انحذف د. {doctor} | Dr {doctor} deleted |
| `doctors_toast_cancelled` | انلغى موعد {name} ووصل السبب | {name}'s appointment cancelled and the reason sent |
| `doctors_toast_cancelled_all.one` | انلغى الموعد ووصل السبب | {} appointment cancelled and the reason sent |
| `doctors_toast_cancelled_all.two` | انلغى الموعدين ووصل السبب | (Arabic-only plural form) |
| `doctors_toast_cancelled_all.few` | انلغت {} مواعيد ووصل السبب | (Arabic-only plural form) |
| `doctors_toast_cancelled_all.many` | انلغى {} موعد ووصل السبب | (Arabic-only plural form) |
| `doctors_toast_cancelled_all.other` | انلغى {} موعد ووصل السبب | {} appointments cancelled and the reason sent |
| `doctors_add_title` | إضافة طبيب | Add doctor |
| `doctors_add_sub` | اختار التخصص اللي بيشتغل فيه الطبيب. تقدر تضيفه لتخصص ثاني بعدين. | Choose the speciality the doctor works in. You can add them to another speciality later. |
| `doctors_speciality` | التخصص | Speciality |
| `doctors_continue` | متابعة | Continue |
| `doctors_pick_speciality` | اختار التخصص أول. | Choose the speciality first. |
| `doctors_link_title` | إضافة طبيب في «{name}» | Add a doctor to “{name}” |
| `doctors_link_sub` | الطبيب الموجود يدخل بنفس بياناته وأوقاته. تختار له خدمات هالتخصص بس. | An existing doctor keeps their details and times. You only choose their services in this speciality. |
| `doctors_link_kind` | نوع الإضافة | Kind of addition |
| `doctors_link_new` | طبيب جديد | New doctor |
| `doctors_link_existing` | طبيب موجود | Existing doctor |
| `doctors_link_already` | د. {name} موجود في هالتخصص من قبل. | Dr {name} is already in this speciality. |
| `doctors_link_none` | ما في طبيب ثاني بالفرع تضيفه لهالتخصص. | There is no other doctor in the branch to add to this speciality. |
| `doctors_link_services` | خدماته في «{name}» | Their services in “{name}” |
| `doctors_link_submit` | إضافة للتخصص | Add to speciality |
| `doctors_link_pick` | اختار الطبيب أول. | Choose the doctor first. |
| `doctors_delete_title` | حذف د. {name} | Delete Dr {name} |
| `doctors_delete_has.one` | عنده موعد قادم. ألغه أول، وبعدها يشتغل «حذف الطبيب». | They have {} upcoming appointment. Cancel it first, then “Delete doctor” works. |
| `doctors_delete_has.two` | عنده موعدين قادمين. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has.few` | عنده {} مواعيد قادمة. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has.many` | عنده {} موعد قادم. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has.other` | عنده {} موعد قادم. ألغها أول، وبعدها يشتغل «حذف الطبيب». | They have {} upcoming appointments. Cancel them first, then “Delete doctor” works. |
| `doctors_delete_has_female.one` | عندها موعد قادم. ألغه أول، وبعدها يشتغل «حذف الطبيب». | She has {} upcoming appointment. Cancel it first, then “Delete doctor” works. |
| `doctors_delete_has_female.two` | عندها موعدين قادمين. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has_female.few` | عندها {} مواعيد قادمة. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has_female.many` | عندها {} موعد قادم. ألغها أول، وبعدها يشتغل «حذف الطبيب». | (Arabic-only plural form) |
| `doctors_delete_has_female.other` | عندها {} موعد قادم. ألغها أول، وبعدها يشتغل «حذف الطبيب». | She has {} upcoming appointments. Cancel them first, then “Delete doctor” works. |
| `doctors_delete_when` | {date} · {time} | {date} · {time} |
| `doctors_cancel_one` | إلغاء | Cancel |
| `doctors_cancel_one_label` | إلغاء موعد {name} | Cancel {name}'s appointment |
| `doctors_reason_hint` | كل مريض يوصله «تم إلغاء الموعد» مع هالسبب. | Each patient gets “Appointment cancelled” with this reason. |
| `doctors_reason_missing` | اكتب سبب الإلغاء. يوصل لكل مريض مع إشعار الإلغاء. | Write the reason. Each patient gets it with the cancellation notice. |
| `doctors_cancel_all` | إلغاء كل المواعيد ({count}) | Cancel all appointments ({count}) |
| `doctors_delete_button` | حذف الطبيب | Delete doctor |
| `doctors_delete_note` | الحذف على طول: يختفي الطبيب من برنامج المرضى. | Deletion is immediate: the doctor disappears from the patient app. |
| `doctors_delete_wait` | ألغِ مواعيده القادمة أول. | Cancel their upcoming appointments first. |
| `doctors_delete_no_bookings` | ما عنده مواعيد قادمة. | No upcoming appointments. |

## times (developer translation, 57)

| Key | Arabic | English |
|---|---|---|
| `times_booked` | هالوقت عليه موعد. ألغِ الموعد مع السبب أول. | This time has an appointment. Cancel it with a reason first. |
| `times_booked_copy` | في أوقات عليها مواعيد بأيام ثانية. ألغِ مواعيدها مع السبب أول. | Some times on other days have appointments. Cancel them with a reason first. |
| `times_add_title` | إضافة وقت · {day} | Add a time · {day} |
| `times_edit_title` | تعديل وقت · {day} | Change a time · {day} |
| `times_sheet_sub` | د. {name} · الأوقات كل ربع ساعة | Dr {name} · times every quarter hour |
| `times_sheet_sub_new` | الأوقات كل ربع ساعة | Times every quarter hour |
| `times_period` | الفترة | Part of day |
| `times_grid` | الأوقات | Times |
| `times_taken_note` | الأوقات المشطوبة موجودة من قبل بهاليوم. | Struck-out times are already on this day. |
| `times_add_button` | إضافة {time} | Add {time} |
| `times_save_button` | حفظ {time} | Save {time} |
| `times_pick` | اختار وقت من الجدول. | Choose a time from the grid. |
| `times_intro` | العيادة تكتب كل وقت موعد بيدها، لكل طبيب ولكل يوم. ما في مدة ثابتة. أي إضافة أو تعديل للأوقات يطلع للمريض بعد «حدّث وانشر». | The clinic writes every appointment time by hand, for each doctor and each day. There is no fixed length. Patients see added or changed times after “Update and publish”. |
| `times_doctor` | الطبيب | Doctor |
| `times_specialities.two` | تخصصين | (Arabic-only plural form) |
| `times_specialities.few` | {} تخصصات | (Arabic-only plural form) |
| `times_specialities.many` | {} تخصص | (Arabic-only plural form) |
| `times_specialities.other` | {} تخصص | {} specialities |
| `times_on_leave` | الطبيب في إجازة لين {date} | The doctor is on leave until {date} |
| `times_on_leave_female` | الطبيبة في إجازة لين {date} | The doctor is on leave until {date} |
| `times_week` | أوقات الأسبوع | Weekly times |
| `times_week_note` | اضغط على الوقت عشان تعدله، و«×» عشان تحذفه. الوقت اللي عليه موعد ما ينحذف ولا يتعدل إلا بعد إلغاء الموعد مع السبب. | Tap a time to change it, and “×” to delete it. A time with an appointment can't be deleted or changed until the appointment is cancelled with a reason. |
| `times_copied` | انسخت أوقات الأحد لكل الأيام اللي يداوم فيها | Sunday's times copied to every working day |
| `times_leaves` | إجازات واستثناءات | Leave and exceptions |
| `times_leaves_sub` | تواريخ يختلف فيها دوام الطبيب عن الأسبوع العادي. أيام الإجازة ما تطلع فيها أوقات للمريض. | Dates when the doctor's hours differ from the usual week. Patients see no times on leave days. |
| `times_leave_range` | {from} – {to} | {from} – {to} |
| `times_leave_day` | {date} · ما يداوم | {date} · Not working |
| `times_leave_counts` | حجز من البرنامج: {app} · حجز بالتلفون: {phone} | Booked in the app: {app} · Booked by phone: {phone} |
| `times_leave_bookings` | المواعيد | Appointments |
| `times_leave_none` | بلا مواعيد | No appointments |
| `times_leave_delete` | حذف الإجازة | Delete leave |
| `times_leave_new` | + إضافة إجازة | + Add leave |
| `times_leave_title` | إضافة إجازة | Add leave |
| `times_leave_sub` | د. {name} · أيام الإجازة ما تطلع فيها أوقات للمريض | Dr {name} · Patients see no times on leave days |
| `times_leave_saved_title` | مواعيد بأيام الإجازة | Appointments on leave days |
| `times_leave_saved_sub` | د. {name} · {range} | Dr {name} · {range} |
| `times_leave_from` | من | From |
| `times_leave_to` | إلى | To |
| `times_leave_alert.one` | عند الطبيب موعد محجوز خلال فترة الإجازة | The doctor has {} appointment booked during the leave |
| `times_leave_alert.two` | عند الطبيب موعدين محجوزين خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert.few` | عند الطبيب {} مواعيد محجوزة خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert.many` | عند الطبيب {} موعد محجوز خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert.other` | عند الطبيب {} موعد محجوز خلال فترة الإجازة | The doctor has {} appointments booked during the leave |
| `times_leave_alert_female.one` | عند الطبيبة موعد محجوز خلال فترة الإجازة | The doctor has {} appointment booked during the leave |
| `times_leave_alert_female.two` | عند الطبيبة موعدين محجوزين خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert_female.few` | عند الطبيبة {} مواعيد محجوزة خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert_female.many` | عند الطبيبة {} موعد محجوز خلال فترة الإجازة | (Arabic-only plural form) |
| `times_leave_alert_female.other` | عند الطبيبة {} موعد محجوز خلال فترة الإجازة | The doctor has {} appointments booked during the leave |
| `times_leave_app` | حجز من البرنامج | Booked in the app |
| `times_leave_phone` | حجز بالتلفون | Booked by phone |
| `times_leave_row` | {date} · {time} · {name} | {date} · {time} · {name} |
| `times_leave_phone_note` | العيادة تتواصل معاهم بنفسها. | The clinic contacts them itself. |
| `times_leave_cancel` | إلغاء مواعيدهم | Cancel their appointments |
| `times_leave_confirm` | تأكيد إلغاء مواعيدهم ({count}) | Confirm cancelling their appointments ({count}) |
| `times_leave_note` | الإجازة تنحفظ عادي، والمواعيد ما تنلغي بروحها. «إلغاء مواعيدهم» يلغيها كلها مرة وحدة مع السبب، وكل مريض يوصله إشعار الإلغاء. | The leave is saved as usual, and the appointments aren't cancelled by themselves. “Cancel their appointments” cancels them all at once with the reason, and each patient gets the cancellation notice. |
| `times_leave_added` | انضافت الإجازة | Leave added |
| `times_leave_deleted` | انحذفت الإجازة | Leave deleted |

## profile (developer translation, 75)

| Key | Arabic | English |
|---|---|---|
| `profile_intro` | بيانات الفرع وأوقات عمله وصوره. التخصصات والأطباء من صفحتهم. أي تعديل يطلع للمريض بعد «حدّث وانشر». | The branch's details, opening hours and photos. Specialities and doctors have their own page. Patients see any change after “Update and publish”. |
| `profile_data` | بيانات العيادة | Clinic details |
| `profile_name_ar` | اسم الفرع بالعربي | Branch name in Arabic |
| `profile_name_en` | اسم الفرع بالإنجليزي | Branch name in English |
| `profile_governorate` | المحافظة | Governorate |
| `profile_area` | المنطقة | Area |
| `profile_area_hint` | المحافظات والمناطق من قائمة الإدارة، بالعربي والإنجليزي. | Governorates and areas come from the admin's list, in Arabic and English. |
| `profile_address_ar` | العنوان بالعربي | Address in Arabic |
| `profile_address_en` | العنوان بالإنجليزي | Address in English |
| `profile_phone` | رقم تلفون العيادة | Clinic phone number |
| `profile_maps` | رابط خرائط جوجل | Google Maps link |
| `profile_maps_found` | ✓ تم تحديد الموقع | ✓ Location found |
| `profile_maps_hint` | لما المريض يضغط على العنوان، يفتح خرائط جوجل. | When a patient taps the address, Google Maps opens. |
| `profile_hours` | أوقات عمل العيادة | Clinic opening hours |
| `profile_hours_sub` | تطلع للمريض في صفحة العيادة. غير أوقات مواعيد الأطباء. | Patients see them on the clinic page. Not the doctors' appointment times. |
| `profile_day_open` | مفتوح | Open |
| `profile_day_closed` | مغلق | Closed |
| `profile_close_day` | مغلق | Closed |
| `profile_open_day` | فتح اليوم | Open the day |
| `profile_add_period` | + فترة | + Period |
| `profile_delete_period` | حذف الفترة | Delete period |
| `profile_period_from` | بداية الفترة · {day} | Period starts · {day} |
| `profile_period_to` | نهاية الفترة · {day} | Period ends · {day} |
| `profile_period_pick` | اختيار {time} | Choose {time} |
| `profile_period_choose` | اختيار | Choose |
| `profile_period_order` | نهاية الفترة لازم تكون بعد بدايتها. | A period must end after it starts. |
| `profile_period_overlap` | الفترات بنفس اليوم ما تتداخل. | Periods on the same day can't overlap. |
| `profile_insurance` | التأمين | Insurance |
| `profile_insurance_sub` | اختاروا شركات التأمين اللي يقبلها هالفرع. تطلع للمريض في صفحة العيادة وفي الفلتر. | Choose the insurance companies this branch accepts. Patients see them on the clinic page and in the filter. |
| `profile_insurance_group` | شركات التأمين | Insurance companies |
| `profile_insurance_missing` | شركة التأمين مو موجودة في القائمة؟ تواصلوا مع الإدارة عشان تضيفها. | Company not on the list? Contact the admin to add it. |
| `profile_insurance_none` | ما في شركات تأمين في قائمة الإدارة للحين. | The admin's list has no insurance companies yet. |
| `profile_photos` | الصور | Photos |
| `profile_photos_sub` | ما عندكم شعار أو صور؟ أرسلوها لنا بالواتساب أو الإيميل، أو فريقنا يصممها لكم. | No logo or photos? Send them to us by WhatsApp or email, or our team designs them for you. |
| `profile_logo` | الشعار | Logo |
| `profile_logo_sub` | شعار واحد للعيادة كلها، يطلع لكل الفروع. المقاس المناسب ٥١٢×٥١٢. | One logo for the whole clinic, shown for every branch. Best size 512×512. |
| `profile_change` | تغيير | Change |
| `profile_delete` | حذف | Delete |
| `profile_branch_image` | صورة الفرع | Branch photo |
| `profile_branch_image_sub` | لهالفرع بس. تطلع جنب اسم العيادة في قائمة العيادات. | For this branch only. Shown next to the clinic's name in the list of clinics. |
| `profile_gallery` | صور من داخل العيادة | Photos inside the clinic |
| `profile_gallery_sub` | تطلع فوق صفحة العيادة بنفس هالترتيب، والمريض يسحب بينها. | Shown at the top of the clinic page in this order; patients swipe through them. |
| `profile_gallery_order` | ترتيب الصور | Photo order |
| `profile_gallery_up` | طلّع الصورة {n} | Move photo {n} up |
| `profile_gallery_down` | نزّل الصورة {n} | Move photo {n} down |
| `profile_gallery_delete` | حذف الصورة {n} | Delete photo {n} |
| `profile_gallery_add` | + إضافة صور | + Add photos |
| `profile_gallery_note` | تقدر ترفع صورة وحدة أو أكثر مرة وحدة، وتزيد بعدين. | Upload one photo or several at once, and add more later. |
| `profile_upload_unavailable` | رفع الصور مو متاح للحين. | Photo upload isn't available yet. |
| `profile_save` | حفظ | Save |
| `profile_save_note` | «حفظ» يحفظ التعديل عندكم. يوصل للمرضى بعد «حدّث وانشر». | “Save” keeps the change on your side. Patients get it after “Update and publish”. |
| `profile_saved` | انحفظ ملف العيادة | Clinic profile saved |
| `profile_save_blocked` | ما ينحفظ: في خانات ناقصة أو غلط. | Can't save: some fields are missing or wrong. |
| `profile_missing_title.one` | ما انشر الفرع. ناقص خانة وحدة: | The branch wasn't published. {} field is missing: |
| `profile_missing_title.two` | ما انشر الفرع. ناقص خانتين: | (Arabic-only plural form) |
| `profile_missing_title.few` | ما انشر الفرع. ناقص {} خانات: | (Arabic-only plural form) |
| `profile_missing_title.many` | ما انشر الفرع. ناقص {} خانة: | (Arabic-only plural form) |
| `profile_missing_title.other` | ما انشر الفرع. ناقص {} خانة: | The branch wasn't published. {} fields are missing: |
| `profile_missing_note` | القائمة تتحدث وأنت تكمّل. المرضى للحين يشوفون آخر نسخة منشورة. | The list updates as you fill it in. Patients still see the last published version. |
| `profile_missing_maps` | رابط خرائط جوجل: ما قدرنا نحدد الموقع | Google Maps link: we couldn't find the location |
| `profile_missing_logo` | الشعار، من «الصور» | The logo, under “Photos” |
| `profile_missing_specialities` | تخصص واحد على الأقل، من «التخصصات والأطباء» | At least one speciality, under “Specialities & doctors” |
| `profile_missing_doctors` | بيانات الأطباء، من «التخصصات والأطباء» | Doctors' details, under “Specialities & doctors” |
| `profile_error_name_ar` | اكتب اسم الفرع بالعربي. المسافات بس ما تنحسب. | Write the branch name in Arabic. Spaces alone don't count. |
| `profile_error_name_en` | اكتب اسم الفرع بالإنجليزي. المسافات بس ما تنحسب. | Write the branch name in English. Spaces alone don't count. |
| `profile_error_governorate` | اختار المحافظة. | Choose the governorate. |
| `profile_error_area` | اختار المنطقة. | Choose the area. |
| `profile_error_address_ar` | اكتب العنوان بالعربي. المسافات بس ما تنحسب. | Write the address in Arabic. Spaces alone don't count. |
| `profile_error_address_en` | اكتب العنوان بالإنجليزي. المسافات بس ما تنحسب. | Write the address in English. Spaces alone don't count. |
| `profile_error_phone` | اكتب رقم تلفون العيادة. | Write the clinic's phone number. |
| `profile_error_phone_length` | رقم التلفون ٨ أرقام. | The phone number has 8 digits. |
| `profile_error_maps` | حط رابط خرائط جوجل للعيادة. | Add the clinic's Google Maps link. |
| `profile_error_maps_google` | الرابط لازم يكون من خرائط جوجل. | The link must be from Google Maps. |
| `profile_error_maps_unresolved` | ما قدرنا نحدد الموقع من هالرابط. افتح المكان في خرائط جوجل، اضغط «مشاركة»، وانسخ الرابط. | We couldn't find the location from this link. Open the place in Google Maps, tap “Share” and copy the link. |
| `profile_error_hours` | حدد أوقات يوم واحد على الأقل. | Set the hours of at least one day. |

## offers (developer translation, 48)

| Key | Arabic | English |
|---|---|---|
| `offers_intro` | أي إضافة أو تعديل أو إيقاف أو حذف للعرض يطلع للمريض بعد «حدّث وانشر». الخصم للحجز من البرنامج بس. | Any offer you add, edit, pause or delete reaches patients after «Update and publish». The discount is for app bookings only. |
| `offers_new` | + عرض جديد | + New offer |
| `offers_request_ad` | اطلب إعلان | Request an ad |
| `offers_badge` | خصم | off |
| `offers_percent` | {n}٪ | {n}% |
| `offers_booked_none` | ما انحجز فيه للحين | Not booked yet |
| `offers_booked.one` | انحجز فيه موعد واحد | Booked once |
| `offers_booked.two` | انحجز فيه موعدين | (Arabic-only plural form) |
| `offers_booked.few` | انحجز فيه {} مواعيد | (Arabic-only plural form) |
| `offers_booked.many` | انحجز فيه {} موعد | (Arabic-only plural form) |
| `offers_booked.other` | انحجز فيه {} موعد | Booked {} times |
| `offers_status_active` | فعّال | Active |
| `offers_status_later` | يبدأ بعدين | Starts later |
| `offers_status_paused` | موقوف | Paused |
| `offers_status_expired` | منتهي | Ended |
| `offers_pause` | إيقاف | Pause |
| `offers_resume` | تشغيل | Resume |
| `offers_edit` | تعديل | Edit |
| `offers_delete` | حذف | Delete |
| `offers_paused` | انوقف العرض | Offer paused |
| `offers_resumed` | اشتغل العرض | Offer resumed |
| `offers_deleted` | انحذف العرض | Offer deleted |
| `offers_saved` | انحفظ العرض | Offer saved |
| `offers_empty` | ما في عروض لهالفرع للحين. | No offers for this branch yet. |
| `offers_form_new` | عرض جديد | New offer |
| `offers_form_edit` | تعديل العرض | Edit offer |
| `offers_percent_label` | نسبة الخصم | Discount |
| `offers_percent_sign` | ٪ | % |
| `offers_percent_hint` | من ١ لين ١٠٠ | From 1 to 100 |
| `offers_speciality` | التخصص | Speciality |
| `offers_other` | أخرى (اكتب العرض بنفسك) | Other (write the offer yourself) |
| `offers_services` | الخدمات | Services |
| `offers_services_hint` | بس خدمات التخصص المختار. «أخرى» تبدّل الخدمات بنص تكتبه (لين ٦٠ حرف). | Only the services of the chosen speciality. «Other» replaces the services with text you write (up to 60 characters). |
| `offers_text` | نص العرض | Offer text |
| `offers_text_hint` | يطلع للمريض بدال اسم الخدمة. | Shown to patients instead of a service name. |
| `offers_from` | من | From |
| `offers_to` | إلى | To |
| `offers_preview` | كذا يشوفه المريض | What patients see |
| `offers_preview_off` | خصم {percent} | {percent} off |
| `offers_save` | حفظ العرض | Save offer |
| `offers_save_blocked` | ما ينحفظ: في خانات ناقصة أو غلط. | Can't save: some fields are missing or wrong. |
| `offers_error_percent` | اكتب نسبة من ١ لين ١٠٠. | Enter a discount from 1 to 100. |
| `offers_error_speciality` | اختار التخصص. | Choose the speciality. |
| `offers_error_services` | اختار خدمة وحدة على الأقل. | Choose at least one service. |
| `offers_error_text` | اكتب نص العرض. | Write the offer text. |
| `offers_error_text_length` | نص العرض لين ٦٠ حرف. | The offer text is up to 60 characters. |
| `offers_error_date` | اختار التاريخ. | Choose the date. |
| `offers_error_order` | تاريخ النهاية لازم يكون بعد البداية. | The end date must be after the start date. |

## ads (developer translation, 39)

| Key | Arabic | English |
|---|---|---|
| `ads_title` | اطلب إعلان | Request an ad |
| `ads_new` | طلب جديد | New request |
| `ads_type` | نوع الإعلان | Ad type |
| `ads_banner` | بنر | Banner |
| `ads_most_searched` | الأكثر بحثًا | Most searched |
| `ads_start` | يبدأ من | Starts on |
| `ads_start_hint` | أقرب تاريخ: غدًا | Earliest date: tomorrow |
| `ads_weeks` | عدد الأسابيع | Number of weeks |
| `ads_weeks_hint` | من ١ لين ١٢ أسبوع | From 1 to 12 weeks |
| `ads_weeks_count.one` | أسبوع | 1 week |
| `ads_weeks_count.two` | أسبوعين | (Arabic-only plural form) |
| `ads_weeks_count.few` | {} أسابيع | (Arabic-only plural form) |
| `ads_weeks_count.many` | {} أسبوع | (Arabic-only plural form) |
| `ads_weeks_count.other` | {} أسبوع | {} weeks |
| `ads_days.one` | يوم واحد | 1 day |
| `ads_days.two` | يومين | (Arabic-only plural form) |
| `ads_days.few` | {} أيام | (Arabic-only plural form) |
| `ads_days.many` | {} يوم | (Arabic-only plural form) |
| `ads_days.other` | {} يوم | {} days |
| `ads_period` | الفترة: {period} ({days}) | Period: {period} ({days}) |
| `ads_image` | صورة الإعلان | Ad image |
| `ads_upload` | + رفع صورة | + Upload image |
| `ads_image_hint` | المقاس المناسب ١٤٤٠ × ٦٠٠ بكسل. أو أرسلها بالإيميل أو الواتساب. | Recommended size 1440 × 600 px. Or send it by email or WhatsApp. |
| `ads_upload_unavailable` | رفع الصور مو متاح للحين. | Photo upload isn't available yet. |
| `ads_send` | أرسل الطلب | Send request |
| `ads_contact` | اطلب عن طريق الواتساب أو الإيميل | Request by WhatsApp or email |
| `ads_contact_unavailable` | فتح الواتساب والإيميل مو متاح للحين. | Opening WhatsApp and email isn't available yet. |
| `ads_sent` | انرسل الطلب للإدارة | Request sent to admin |
| `ads_mine` | طلباتي | My requests |
| `ads_status_new` | جديد | New |
| `ads_status_booked` | محجوز | Booked |
| `ads_status_declined` | ما تم الحجز | Not booked |
| `ads_asked` | طلبت: {period} ({weeks}) | Requested: {period} ({weeks}) |
| `ads_booked_period` | الفترة المحجوزة: {period} | Booked period: {period} |
| `ads_admin_message` | رسالة الإدارة: | Message from admin: |
| `ads_none` | ما طلبت إعلانات للحين. | No ad requests yet. |
| `ads_error_type` | اختار نوع الإعلان. | Choose the ad type. |
| `ads_error_start` | اختار تاريخ البداية. | Choose the start date. |
| `ads_error_weeks` | اختار عدد الأسابيع. | Choose the number of weeks. |

## settings (developer translation, 71)

| Key | Arabic | English |
|---|---|---|
| `settings_account` | الحساب | Account |
| `settings_account_sub` | تدخل بنفس الإيميل وكلمة المرور من أي جهاز. إذا الحساب فيه أكثر من فرع، تختار الفرع من فوق. | You sign in with the same email and password from any device. If the account has more than one branch, pick the branch from the top. |
| `settings_name_ar` | اسم العيادة بالعربي | Clinic name in Arabic |
| `settings_name_en` | اسم العيادة بالإنجليزي | Clinic name in English |
| `settings_name_save` | حفظ اسم العيادة | Save clinic name |
| `settings_name_saved` | انحفظ اسم العيادة | Clinic name saved |
| `settings_error_name_ar` | اكتب اسم العيادة بالعربي | Enter the clinic name in Arabic |
| `settings_error_name_en` | اكتب اسم العيادة بالإنجليزي | Enter the clinic name in English |
| `settings_email` | إيميل العيادة | Clinic email |
| `settings_email_change` | تغيير الإيميل | Change email |
| `settings_email_change_reason` | تغيير الإيميل ما انرسم بعد. | Changing the email is not designed yet. |
| `settings_password` | تغيير كلمة المرور | Change password |
| `settings_password_current` | كلمة المرور الحالية | Current password |
| `settings_password_new` | كلمة المرور الجديدة | New password |
| `settings_password_confirm` | تأكيد كلمة المرور الجديدة | Confirm new password |
| `settings_password_save` | تغيير كلمة المرور | Change password |
| `settings_password_changed` | تغيّرت كلمة المرور | Password changed |
| `settings_error_current_missing` | اكتب كلمة المرور الحالية | Enter the current password |
| `settings_error_next_missing` | اكتب كلمة المرور الجديدة | Enter the new password |
| `settings_error_confirm_missing` | أكّد كلمة المرور الجديدة | Confirm the new password |
| `settings_error_password_wrong` | كلمة المرور الحالية غلط | The current password is wrong |
| `settings_error_password_mismatch` | التأكيد مو نفس كلمة المرور الجديدة | The confirmation doesn't match the new password |
| `settings_freeze` | تجميد الفرع | Freeze branch |
| `settings_freeze_desc` | التجميد يوقف الحجز الجديد لهالفرع بس، والفرع يبقى ظاهر للمرضى. المواعيد المحجوزة تكمل عادي، وتقدرون تعدلون وتنشرون. الفروع الثانية ما تتأثر. | Freezing stops new bookings for this branch only. The branch stays visible to patients. Booked appointments carry on, and you can still edit and publish. Other branches are not affected. |
| `settings_freeze_action` | طلب تجميد الفرع | Request freeze |
| `settings_freeze_pending_note` | أرسلتوا الطلب {date}. الفرع يشتغل عادي لين توافق الإدارة. | You sent the request on {date}. The branch works as usual until the admin approves. |
| `settings_freeze_rejected_note` | رفضت الإدارة طلب التجميد اللي أرسلتوه {date}. الفرع يشتغل عادي، وتقدرون تقدمون طلب جديد. | The admin refused the freeze request you sent on {date}. The branch works as usual, and you can send a new request. |
| `settings_freeze_sent` | انرسل طلب التجميد للإدارة | Freeze request sent to the admin |
| `settings_freeze_confirm_title` | تجميد «{branch}»؟ | Freeze “{branch}”? |
| `settings_freeze_confirm_1` | الطلب يروح للإدارة، والفرع يشتغل عادي لين توافق. | The request goes to the admin, and the branch works as usual until they approve. |
| `settings_freeze_confirm_2` | بعد الموافقة يوقف الحجز الجديد، والفرع يبقى ظاهر للمرضى. | After approval, new bookings stop and the branch stays visible to patients. |
| `settings_freeze_confirm_3` | المواعيد المحجوزة تكمل عادي، وتقدرون تعدلون وتنشرون. | Booked appointments carry on, and you can still edit and publish. |
| `settings_freeze_confirm_4` | الفروع الثانية ما تتأثر، وتقدرون تلغون الطلب وهو عند الإدارة. | Other branches are not affected, and you can cancel the request while it is with the admin. |
| `settings_freeze_confirm_send` | أرسل طلب التجميد | Send freeze request |
| `settings_delete` | حذف الفرع | Delete branch |
| `settings_delete_desc` | الطلب لهالفرع بس، والفروع الثانية ما تتأثر. ما ينحذف إلا بعد موافقة الإدارة، والمواعيد اللي انحجزت قبل الموافقة ما تنلغي. تقدرون تطلبون استرجاعه خلال سنتين من الحذف. إذا هذا آخر فرع في الحساب، ينحذف الحساب كله. | The request is for this branch only; other branches are not affected. It is deleted only after the admin approves, and appointments booked before approval are not cancelled. You can ask to restore it within two years of deletion. If this is the last branch in the account, the whole account is deleted. |
| `settings_delete_action` | طلب حذف الفرع | Request branch deletion |
| `settings_delete_pending_note` | أرسلتوا الطلب {date}. الفرع يشتغل عادي لين توافق الإدارة. | You sent the request on {date}. The branch works as usual until the admin approves. |
| `settings_delete_rejected_note` | رفضت الإدارة طلب الحذف اللي أرسلتوه {date}. الفرع باقي يشتغل عادي. | The admin refused the deletion request you sent on {date}. The branch keeps working. |
| `settings_delete_sent` | انرسل طلب الحذف للإدارة | Deletion request sent to the admin |
| `settings_delete_approved` | وافقت الإدارة على حذف الفرع | The admin approved deleting the branch |
| `settings_delete_approved_note` | ما في حجز جديد في هالفرع. المواعيد اللي انحجزت قبل الموافقة تكمل عادي. | There are no new bookings at this branch. Appointments booked before approval carry on. |
| `settings_delete_remaining` | مواعيد باقية | Appointments left |
| `settings_delete_last` | آخر موعد | Last appointment |
| `settings_delete_last_value` | {date} · {time} | {date} · {time} |
| `settings_delete_approved_after` | بعد آخر موعد ينحذف الفرع، ويبدأ عدّ السنتين للاسترجاع. لين ذاك الوقت تقدرون تلغون الطلب. | After the last appointment the branch is deleted and the two years to restore it start. Until then you can cancel the request. |
| `settings_delete_confirm_title` | حذف «{branch}»؟ | Delete “{branch}”? |
| `settings_delete_confirm_1` | الطلب يروح للإدارة، والفرع يشتغل عادي لين توافق. | The request goes to the admin, and the branch works as usual until they approve. |
| `settings_delete_confirm_2` | بعد الموافقة يوقف الحجز الجديد، والمواعيد المحجوزة تكمل لين آخر موعد. | After approval, new bookings stop and booked appointments carry on until the last one. |
| `settings_delete_confirm_3` | تقدرون تلغون الطلب لين آخر موعد. | You can cancel the request until the last appointment. |
| `settings_delete_confirm_4` | بعد الحذف عندكم سنتين تطلبون فيها استرجاع الفرع. | After deletion you have two years to ask to restore the branch. |
| `settings_delete_confirm_send` | أرسل طلب الحذف | Send deletion request |
| `settings_delete_last_title` | حذف آخر فرع في الحساب | Delete the last branch in the account |
| `settings_delete_last_warning` | «{branch}» هو آخر فرع. إذا انحذف، ينحذف حساب العيادة كله. | “{branch}” is the last branch. If it is deleted, the whole clinic account is deleted. |
| `settings_delete_last_1` | الطلب يروح للإدارة، والفرع يشتغل عادي لين توافق. | The request goes to the admin, and the branch works as usual until they approve. |
| `settings_delete_last_2` | بعد الموافقة يوقف الحجز الجديد، والمواعيد المحجوزة تكمل لين آخر موعد. | After approval, new bookings stop and booked appointments carry on until the last one. |
| `settings_delete_last_3` | بعد الحذف ما تقدرون تدخلون إلا لطلب الاسترجاع وتسجيل الخروج. | After deletion you can only open the restore request and log out. |
| `settings_delete_last_4` | عندكم سنتين تطلبون فيها استرجاع الفرع ببياناته. | You have two years to ask to restore the branch with its data. |
| `settings_delete_last_ack` | فاهم إن حساب العيادة كله بينحذف | I understand the whole clinic account will be deleted |
| `settings_delete_last_hint` | زر الإرسال يشتغل بعد ما تأشّر على الإقرار. | The send button works once you tick the acknowledgement. |
| `settings_request_pending` | الطلب عند الإدارة | With the admin |
| `settings_request_rejected` | رفضت الإدارة الطلب | The admin refused |
| `settings_request_approved` | موافق عليه | Approved |
| `settings_request_cancel` | إلغاء الطلب | Cancel request |
| `settings_request_cancelled` | انلغى الطلب | Request cancelled |
| `settings_request_again` | طلب جديد | New request |
| `settings_delete_remaining_count.one` | موعد واحد | 1 appointment |
| `settings_delete_remaining_count.two` | موعدين | (Arabic-only plural form) |
| `settings_delete_remaining_count.few` | {} مواعيد | (Arabic-only plural form) |
| `settings_delete_remaining_count.many` | {} موعد | (Arabic-only plural form) |
| `settings_delete_remaining_count.other` | {} موعد | {} appointments |

## newbranch (developer translation, 43)

| Key | Arabic | English |
|---|---|---|
| `newbranch_intro` | صفحة فاضية للفرع. عبّوا بياناته، وبعدها أضيفوا أطباءه وأوقاتهم، وبعدها «إرسال للمراجعة». الفرع ما يطلع للمرضى إلا بعد موافقة الإدارة ونشره. | An empty page for the branch. Fill in its details, then add its doctors and their times, then “Send for review”. The branch only reaches patients after the admin approves and you publish it. |
| `newbranch_steps_label` | خطوات الفرع الجديد | New branch steps |
| `newbranch_step_data` | بيانات الفرع | Branch details |
| `newbranch_step_doctors` | التخصصات والأطباء | Specialities and doctors |
| `newbranch_step_times` | أوقات المواعيد | Appointment times |
| `newbranch_data_todo` | عبّها تحت واحفظها | Fill them in below and save |
| `newbranch_data_done` | محفوظة: {name} | Saved: {name} |
| `newbranch_doctors_locked` | تتفعل بعد حفظ البيانات | Opens after the details are saved |
| `newbranch_doctors_todo` | أضيفوا تخصص وطبيب | Add a speciality and a doctor |
| `newbranch_doctors_done` | {specialities}، {doctors} | {specialities}, {doctors} |
| `newbranch_times_locked` | تتفعل بعد إضافة الأطباء | Opens after the doctors are added |
| `newbranch_times_todo` | حددوا أوقات كل طبيب | Set each doctor's times |
| `newbranch_times_done` | لكل طبيب أوقاته | Every doctor has times |
| `newbranch_edit` | تعديل | Edit |
| `newbranch_continue` | كمّل | Continue |
| `newbranch_data` | بيانات الفرع | Branch details |
| `newbranch_phone` | رقم تلفون الفرع | Branch phone |
| `newbranch_area_hint` | المحافظات والمناطق من قائمة الإدارة. | Governorates and areas come from the admin's list. |
| `newbranch_maps_hint` | افتح المكان في خرائط جوجل، اضغط «مشاركة»، وانسخ الرابط. | Open the place in Google Maps, tap “Share” and copy the link. |
| `newbranch_ph_name_ar` | مثلاً: فرع صباح السالم | e.g. فرع صباح السالم |
| `newbranch_ph_name_en` | e.g. Sabah Al-Salem Branch | e.g. Sabah Al-Salem Branch |
| `newbranch_ph_address_ar` | القطعة، الشارع، المبنى | القطعة، الشارع، المبنى |
| `newbranch_ph_address_en` | Block, Street, Building | Block, Street, Building |
| `newbranch_ph_phone` | ________ | ________ |
| `newbranch_ph_maps` | https://maps.google.com/… | https://maps.google.com/… |
| `newbranch_data_note` | أوقات عمل الفرع وصوره وشركات التأمين تكمّلها من «ملف العيادة» بعد الحفظ. | Opening hours, pictures and insurers are completed from “Clinic profile” after saving. |
| `newbranch_save` | حفظ الفرع | Save branch |
| `newbranch_saved` | انحفظ الفرع | Branch saved |
| `newbranch_send` | إرسال للمراجعة | Send for review |
| `newbranch_send_locked` | يشتغل بعد ما تكمّل الخطوات الثلاث. | Works once the three steps are done. |
| `newbranch_send_note` | بعد الإرسال يطلع «بانتظار موافقة الإدارة». الفرع ما ينشر إلا بعد الموافقة. | After sending it shows “Waiting for the admin's approval”. The branch is only published after approval. |
| `newbranch_sent` | انرسل الفرع للمراجعة | Branch sent for review |
| `newbranch_send_incomplete` | الفرع ناقصه بيانات. كمّلوا الخطوات وحاولوا مرة ثانية. | The branch is missing details. Finish the steps and try again. |
| `newbranch_specialities_count.one` | تخصص واحد | 1 speciality |
| `newbranch_specialities_count.two` | تخصصين | (Arabic-only plural form) |
| `newbranch_specialities_count.few` | {} تخصصات | (Arabic-only plural form) |
| `newbranch_specialities_count.many` | {} تخصص | (Arabic-only plural form) |
| `newbranch_specialities_count.other` | {} تخصص | {} specialities |
| `newbranch_doctors_count.one` | طبيب واحد | 1 doctor |
| `newbranch_doctors_count.two` | طبيبين | (Arabic-only plural form) |
| `newbranch_doctors_count.few` | {} أطباء | (Arabic-only plural form) |
| `newbranch_doctors_count.many` | {} طبيب | (Arabic-only plural form) |
| `newbranch_doctors_count.other` | {} طبيب | {} doctors |
