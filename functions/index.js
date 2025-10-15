const { setGlobalOptions } = require("firebase-functions/v2/options");
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

setGlobalOptions({ maxInstances: 10 });
admin.initializeApp();
const db = admin.firestore();


exports.sendNewRequestNotification = onDocumentCreated("requests/{requestId}", async (event) => {
  const newRequest = event.data.data();
  if (!newRequest) return;

  let title = "New Request";
  let body = "A new request has been added!";
  let dataPayload = {};

  if (newRequest.type === "blood_request") {
    title = "🚨 New Blood Request!";
    body = `Patient: ${newRequest.patientName}, Blood Group: ${newRequest.bloodGroup}`;
    dataPayload = {
      type: "blood_request",
      patientName: newRequest.patientName || "",
      bloodGroup: newRequest.bloodGroup || "",
      units: newRequest.units || "",
      location: newRequest.location || "",
      requestId: newRequest.requestId || "",
    };
  } else if (newRequest.type === "financial_request") {
    title = "💰 New Financial Request!";
    body = `Name: ${newRequest.fullName}, Amount: ${newRequest.amount} PKR`;
    dataPayload = {
      type: "financial_request",
      fullName: newRequest.fullName || "",
      amount: newRequest.amount?.toString() || "",
      reason: newRequest.reason || "",
      requestId: newRequest.requestId || "",
    };
  }

  try {
    const tokensSnapshot = await db.collection("userTokens").get();
    const tokens = tokensSnapshot.docs
      .map(doc => doc.data())
      .filter(doc => doc.userId !== newRequest.userId)
      .map(doc => doc.token)
      .filter(Boolean);

    if (tokens.length === 0) {
      console.log("No tokens found.");
      return;
    }

    const message = {
      notification: { title, body },
      data: dataPayload,
    };

    const response = await admin.messaging().sendMulticast({
      tokens,
      ...message,
    });

    console.log("Notifications sent for new request:", response.successCount);
  } catch (error) {
    console.error("Error sending new request notifications:", error);
  }
});


exports.sendDonationNotification = onDocumentCreated("requests/{requestId}/donors/{donorId}", async (event) => {
  const donor = event.data.data();
  if (!donor) return;

  const requestOwnerId = donor.requestOwnerId;
  if (!requestOwnerId) return;

  try {
    const tokenSnap = await db.collection("userTokens")
      .where("userId", "==", requestOwnerId)
      .limit(1)
      .get();

    if (tokenSnap.empty) {
      console.log(`No token found for request owner: ${requestOwnerId}`);
      return;
    }

    const token = tokenSnap.docs[0].data().token;

    const message = {
      notification: {
        title: "❤️ New Donor Response!",
        body: `Donor ${donor.donorName} is willing to help. Check details.`,
      },
      data: {
        type: "donor_response",
        donorName: donor.donorName || "",
        donorBloodGroup: donor.donorBloodGroup || "",
        requestId: donor.requestId || "",
      },
      token,
    };

    await admin.messaging().send(message);
    console.log(`Notification sent to request owner: ${requestOwnerId}`);
  } catch (error) {
    console.error("Error sending donor notification:", error);
  }
});
