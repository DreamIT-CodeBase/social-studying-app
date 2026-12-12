# Tester feedback response

Source: `social_feedback.pdf` supplied for the December 2026 app update. The report says testers saw no crashes or functional discrepancies. It lists four enhancement opportunities and five additional recommendations; it does not identify affected screens, devices, timings, or reproduction steps.

| Feedback | Review and response |
| --- | --- |
| Replace WebViews with native UI | The Flutter app source and dependencies contain no WebView implementation. The main student screens are Flutter widgets. External purchase and account flows use `url_launcher` to leave the app. No WebView replacement was warranted from the evidence provided. |
| Improve Play Store description | Draft student listing copy is in `play_store_assets/student_listing_draft.md` for Play Console review. Search-volume claims were deliberately omitted because the report supplied no keyword data. |
| Add a rate action | Both student profile styles now include **Rate the app** on Android. It opens the student Play listing through the Play Store with a browser fallback. This is user initiated, so there is no intrusive prompt. |
| Add a share action | Both student profile styles now include **Share the app** on Android. It opens the system share sheet with the student listing URL and a short suggested message. |
| Quick onboarding tutorial | An interactive first launch tour already exists in `app_tour_sheet.dart` and is launched from the student home/permission onboarding flow. |
| Feedback mechanism | Both profile styles now have **Send feedback**, which opens an email to the published support address. |
| Refresh study content and question types | Study materials are workspace administered and question formats already include multiple choice, true or false, and written responses. A content refresh requires new approved material, not an app code change. |
| Improve analytics | Student progress and mastery views and an admin workspace analytics screen already exist. The report gives no missing metric or expected calculation to implement safely. |
| Accessibility options | The app has an accessibility and study protection entry in both profile styles. A targeted accessibility audit with device and screen details is still needed to identify specific barriers. |

The Play listing draft and native actions require a release/publishing step before testers can see them. The Play listing text has not been submitted.
