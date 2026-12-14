# FlaggedFlow

Your flagged Outlook emails as a task list. Prioritise them, plan them on a board or across your week, chase people who haven't replied, then reply and archive when they're done.

**Open it:** https://alex13p.github.io/FlaggedFlow/

It works on a computer or a phone. On Android, open it in Chrome and choose **Add to Home screen** (or **Install app**) to get an icon that opens it like any other app.

## Where your data lives

Everything is stored in your own Microsoft 365 account. FlaggedFlow has no server and no database.

- **Tasks** are your flagged emails. Priority and status are Outlook categories. Notes, checklists, chase dates and due dates are saved on the email itself, in a hidden property.
- **Calendar slots and chase reminders** go in a calendar called "Flagged". Each entry carries the ID of its task's email, so any device can tidy up entries for tasks you finish in Outlook.
- **Your signature and reply templates** are saved in OneDrive, in the app's own folder (Apps › your app registration's name).

The only things kept on each device are your sign-in, display preferences and the app registration IDs below.

## Setting it up for your organisation

FlaggedFlow signs in through an app registration in your organisation's Microsoft Entra ID. Create one once, then share a setup link with your colleagues.

1. In the [Entra admin center](https://entra.microsoft.com), go to **App registrations → New registration**. Choose *Accounts in this organisational directory only*.
2. Under **Redirect URI**, choose **Single-page application (SPA)** and enter `https://alex13p.github.io/FlaggedFlow/`
   (and `http://localhost:8080/` if you also want to run it from your computer).
3. Under **API permissions**, add these Microsoft Graph *delegated* permissions:
   `User.Read`, `Mail.ReadWrite`, `Mail.Send`, `Calendars.ReadWrite`, `MailboxSettings.ReadWrite`, `Files.ReadWrite.AppFolder`.
   Grant admin consent if your organisation doesn't let users consent to apps.
4. Open FlaggedFlow and enter the **Application (client) ID** and **Directory (tenant) ID** from the registration's Overview page.

The IDs are saved on that device only. To set up another device, or a colleague's, open **Settings → App setup → Copy setup link** and open that link on the other device. The IDs travel after the `#` in the link, which browsers never send to the web server.

## Running it from your own computer (Windows)

1. Copy `config.example.js` to `config.js` and fill in your IDs (or skip this and enter them on first run).
2. Double-click **Start FlaggedFlow.cmd**. It serves the app on http://localhost:8080/ and opens your browser.

## Good to know

- **Mobile and desktop views.** Phones open the mobile view (bottom tabs, full-screen tasks, swipe through Triage) and larger screens open the desktop view. Switch with the phone icon in the desktop header, or **Switch to desktop view** in the mobile menu. The choice is remembered on that device.
- In the mobile view, move tasks between board columns with the ⇄ button, book them into your calendar from Week with the 📅 button, and press and hold a task in Tasks to select several.
- Notifications only appear while FlaggedFlow is open.
