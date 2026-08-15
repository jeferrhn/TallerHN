const {onDocumentUpdated} = require("firebase-functions/v2/firestore");
const {initializeApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");

initializeApp();

// Título/cuerpo del push según el nuevo estado de la cita.
const MENSAJES = {
  confirmada: {titulo: "Cita confirmada", cuerpo: (s) => `Tu cita de ${s} fue confirmada.`},
  en_proceso: {titulo: "Tu vehículo está en proceso", cuerpo: (s) => `El taller ya empezó: ${s}.`},
  completada: {titulo: "¡Tu vehículo está listo!", cuerpo: (s) => `Ya terminamos: ${s}. Puedes pasar a recogerlo.`},
  cancelada: {titulo: "Cita cancelada", cuerpo: (s) => `Tu cita de ${s} fue cancelada.`},
};

// Al cambiar "estado" en un documento de citas, notifica por push al
// cliente dueño (usa el tokenFCM guardado en su perfil). Si no hay
// token o el estado nuevo no tiene mensaje definido, no hace nada.
exports.notificarCambioEstadoCita = onDocumentUpdated("citas/{citaId}", async (event) => {
  const antes = event.data.before.data();
  const despues = event.data.after.data();
  if (antes.estado === despues.estado) return;

  const mensaje = MENSAJES[despues.estado];
  if (!mensaje) return;

  try {
    const clienteDoc = await getFirestore().collection("usuarios").doc(despues.clienteId).get();
    const token = clienteDoc.data()?.tokenFCM;
    if (!token) return;

    await getMessaging().send({
      token,
      notification: {
        title: mensaje.titulo,
        body: mensaje.cuerpo(despues.servicioNombre || "tu servicio"),
      },
      data: {citaId: event.params.citaId, tipo: "cita"},
    });
  } catch (e) {
    console.error("No se pudo enviar la notificación de cita:", e);
  }
});
