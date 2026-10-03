// also used for the FAQPage json-ld (vite.config.js), so only edit questions here
export const FAQ = [
  {
    q: 'Is GalSwipe free?',
    a: 'Yes. GalSwipe is free, with no ads, no account and no sign-up.',
  },
  {
    q: 'Does GalSwipe upload my photos anywhere?',
    a: "No. GalSwipe has no internet permission, so it physically cannot send anything off your phone. It reads photos and videos directly from Android's media library, on the device.",
  },
  {
    q: 'Can I get back photos I deleted by mistake?',
    a: "Yes, on Android 11 and newer. Deleted items go to Android's system trash for 30 days, and GalSwipe's Recently deleted screen restores them with a tap. Android 10 and older have no system trash, so deleting there is permanent and the app says so before you confirm.",
  },
  {
    q: 'Is anything deleted when I swipe left?',
    a: "No. Swiping left only adds an item to a delete queue. Nothing is removed until you review the queue, tap Move to Trash, and allow it in Android's own confirmation dialog.",
  },
  {
    q: 'Will deleting in GalSwipe also remove photos from Google Photos?',
    a: 'No. GalSwipe frees space on your phone. Copies already backed up to the Google Photos cloud stay there, because Google does not let other apps delete from Google Photos.',
  },
  {
    q: 'Can I clean just one album, like WhatsApp Images or Screenshots?',
    a: 'Yes. Every gallery folder, such as Camera, WhatsApp Images, Screenshots or Downloads, gets its own card on the home screen. You can also filter by photos, videos, screenshots or large files.',
  },
  {
    q: 'What happens if I stop halfway through?',
    a: 'Nothing is lost. Progress and your delete selection are saved on every swipe, and the home screen offers to continue exactly where you left off, even after restarting the phone.',
  },
  {
    q: 'Which phones does GalSwipe work on?',
    a: 'Any Android phone running Android 8.0 or newer. On Android 14 and later you can also give GalSwipe access to selected photos only.',
  },
  {
    q: 'Why does my phone warn me when installing it?',
    a: 'GalSwipe is installed as an APK rather than from the Play Store, so Android asks you to allow installs from your browser, and Google Play Protect may offer to scan the app. The APK is signed and targets the latest Android version.',
  },
]
