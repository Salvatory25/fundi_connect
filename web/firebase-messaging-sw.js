importScripts("https://www.gstatic.com/firebasejs/9.10.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.10.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyAIAhFZ-7XItg9ZvjaoQOQbtOQXMAa4dDw",
  authDomain: "fundiconnect-1f09d.firebaseapp.com",
  projectId: "fundiconnect-1f09d",
  storageBucket: "fundiconnect-1f09d.firebasestorage.app",
  messagingSenderId: "1088756939658",
  appId: "1:1088756939658:web:b95fbcb09c749389876673"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title || "New Notification";
  const notificationOptions = {
    body: payload.notification.body || "",
    icon: '/favicon.png'
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});
