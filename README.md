# Nike Store App - Flutter Checkout System 👟

Proyecto final desarrollado para la asignatura de **Electiva III Flutter**, enfocado en la implementación de interfaces de usuario dinámicas y persistencia de datos local.

## 👤 Información del Autor
* **Nombre:** David Fernando Ramírez de la Parra
* **Materia:** Electiva III Flutter
* **Institución:** Universidad Cooperativa de Colombia
* **Fecha:** Marzo 2026

---

## 🚀 Características del Proyecto

Este proyecto simula una experiencia de compra completa en una tienda oficial de Nike, integrando:

* **Catálogo de Productos:** Visualización de calzado con precios en Pesos Colombianos (COP).
* **Carrito de Compras:** Sistema reactivo para agregar/quitar productos y cálculo de total en tiempo real.
* **Pasarela de Pago (Checkout):** Formulario validado para ingreso de tarjetas de crédito con máscaras de entrada.
* **Persistencia con SQLite:** Almacenamiento seguro de tarjetas de crédito para compras futuras, permitiendo la recuperación de datos grabados.

## 🛠️ Tecnologías Utilizadas

* **Framework:** Flutter (Dart)
* **Base de Datos:** `sqflite` (SQLite)
* **Gestión de Formatos:** `intl` & `mask_text_input_formatter`

## 📂 Estructura del Código

Se aplicó una organización por capas para facilitar el mantenimiento:

* `lib/models/`: Clases de datos (`Product`, `PaymentCard`).
* `lib/screens/`: Vistas principales de la aplicación.
* `lib/services/`: Lógica de conexión a Base de Datos (SQLite Service).
* `lib/widgets/`: Estilos globales y componentes visuales.

## 💾 Funcionamiento de la Base de Datos

El sistema gestiona un archivo local llamado `payments.db`. Al confirmar una compra, los datos de la tarjeta se guardan físicamente en el dispositivo. En compras posteriores, el usuario puede consultar su historial de tarjetas directamente desde la base de datos sin necesidad de reingresar la información.

---
© 2026 - Realizado por David Fernando Ramírez de la Parra