import { defineRailway, github, postgres, project, service, volume } from "railway/iac";

export default defineRailway(() => {
  const db = postgres("Postgres");

  const openwaData = volume("openwa-data", { region: "sfo", sizeMB: 500 });

  const OpenWA = service("OpenWA", {
    source: github("dxqxwm6ctk-spec/OpenWA", { checkSuites: false }),
    replicas: { sfo: 1 },
    networking: {
      privateNetworkEndpoint: "openwa",
      serviceDomains: { openwa: {} },
    },
    volumeMounts: {
      "openwa-data": { mountPath: "/app/data" },
    },
    env: {
      NODE_ENV: "production",
      DATABASE_TYPE: "sqlite",
      DATABASE_NAME: "/app/data/openwa.sqlite",
      SESSION_DATA_PATH: "/app/data/sessions",
      STORAGE_LOCAL_PATH: "/app/data/media",
      ENGINE_TYPE: "whatsapp-web.js",
    },
  });

  const khutwaAdmin = service("khutwa-admin", {
    source: github("dxqxwm6ctk-spec/khutwa", {
      branch: "master",
      checkSuites: false,
      rootDirectory: "khutwa-admin",
    }),
    replicas: { sfo: 1 },
    deploy: {
      healthcheckPath: "/",
      restartPolicyType: "ON_FAILURE",
      restartPolicyMaxRetries: 10,
    },
    networking: {
      serviceDomains: { "khutwa-admin": {} },
    },
    env: {
      VITE_API_URL: "https://khutwa-production.up.railway.app",
    },
  });

  const khutwa = service("khutwa", {
    source: github("dxqxwm6ctk-spec/khutwa", {
      branch: "master",
      checkSuites: false,
      rootDirectory: "backend",
    }),
    replicas: { sfo: 1 },
    deploy: {
      healthcheckPath: "/api/health",
      healthcheckTimeout: 300,
      restartPolicyType: "ON_FAILURE",
      restartPolicyMaxRetries: 10,
    },
    env: {
      DATABASE_URL: db.env.DATABASE_URL,
      NODE_ENV: "production",
      JWT_SECRET: { generator: "secret", isSealed: true },
      PORT: "3000",
      ADMIN_PHONE: "962770600234",
      ADMIN_NAME: "Khutwa Admin",
      SEED_DEMO: "false",
      CORS_ORIGINS: "https://khutwa-admin-production.up.railway.app",
      WHATSAPP_PROVIDER: "openwa",
      WHATSAPP_API_URL: "https://openwa-production-5dbf.up.railway.app",
      WHATSAPP_SESSION_ID: "61395c33-6990-4ff7-89ce-d70831ef77af",
      WHATSAPP_API_KEY: { isSealed: true, preserveExisting: true },
      SMS_PROVIDER: "dev",
      SMS_API_URL: "",
      SMS_API_KEY: "",
    },
  });

  return project("accurate-harmony", {
    resources: [db, openwaData, OpenWA, khutwa, khutwaAdmin],
  });
});
