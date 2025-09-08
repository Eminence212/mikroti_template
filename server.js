const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");
const compression = require("compression");
const path = require("path");
const fs = require("fs");

const app = express();
const PORT = process.env.PORT || 3000;

// Chargement des traductions
const translations = {
  fr: JSON.parse(
    fs.readFileSync(path.join(__dirname, "locales", "fr.json"), "utf8")
  ),
  en: JSON.parse(
    fs.readFileSync(path.join(__dirname, "locales", "en.json"), "utf8")
  ),
};

// Langues supportées
const supportedLanguages = ["fr", "en"];
const defaultLanguage = "fr";

// Fonction pour obtenir la langue à partir de la requête
function getLanguage(req) {
  // 1. Vérifier le paramètre de langue dans l'URL
  if (req.query.lang && supportedLanguages.includes(req.query.lang)) {
    return req.query.lang;
  }

  // 2. Vérifier le cookie de langue
  if (
    req.cookies &&
    req.cookies.lang &&
    supportedLanguages.includes(req.cookies.lang)
  ) {
    return req.cookies.lang;
  }

  // 3. Vérifier l'en-tête Accept-Language
  if (req.headers["accept-language"]) {
    const languages = req.headers["accept-language"]
      .split(",")
      .map((lang) => lang.split(";")[0].trim().split("-")[0])
      .filter((lang) => supportedLanguages.includes(lang));

    if (languages.length > 0) {
      return languages[0];
    }
  }

  // 4. Retourner la langue par défaut
  return defaultLanguage;
}

// Fonction pour traduire une clé
function translate(key, lang = defaultLanguage, vars = {}) {
  const langData = translations[lang] || translations[defaultLanguage];
  const keys = key.split(".");
  let value = langData;

  for (const k of keys) {
    value = value[k];
    if (value === undefined) {
      return key; // Retourner la clé si la traduction n'existe pas
    }
  }

  // Remplacer les variables dans la traduction
  if (typeof value === "string") {
    return value.replace(/\$\(([^)]+)\)/g, (match, varName) => {
      return vars[varName] || match;
    });
  }

  return value;
}

// Middleware de sécurité et performance
app.use(
  helmet({
    contentSecurityPolicy: false, // Désactivé pour permettre les scripts inline
    crossOriginEmbedderPolicy: false,
  })
);
app.use(cors());
app.use(compression());
app.use(morgan("combined"));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Middleware pour parser les cookies
app.use((req, res, next) => {
  req.cookies = {};
  if (req.headers.cookie) {
    req.headers.cookie.split(";").forEach((cookie) => {
      const parts = cookie.trim().split("=");
      if (parts.length === 2) {
        req.cookies[parts[0]] = decodeURIComponent(parts[1]);
      }
    });
  }
  next();
});

// Servir les fichiers statiques
app.use(express.static(path.join(__dirname)));

// Simulation des variables MikroTik
const mikrotikVars = {
  username: "demo_user",
  ip: "192.168.1.100",
  mac: "00:11:22:33:44:55",
  hostname: "mikrotik-router",
  uptime: "00:15:30",
  "session-time-left": "02:45:00",
  "session-timeout-secs": 9900,
  "bytes-in-nice": "1.2 MB",
  "bytes-out-nice": "856 KB",
  "bytes-in": 1258291,
  "bytes-out": 876544,
  "remain-bytes-total": 50000000,
  "link-login": "/login",
  "link-login-only": "/login",
  "link-logout": "/logout",
  "link-orig": "http://example.com",
  "link-orig-esc": "http%3A//example.com",
  "link-advert": "/advert",
  "mac-esc": "00%3A11%3A22%3A33%3A44%3A55",
  "chap-id": "12345678",
  "chap-challenge": "abcdef123456",
  error: "",
  "logged-in": "no",
  trial: "yes",
  "login-by": "password",
  "login-by-mac": "no",
  "advert-pending": "no",
  blocked: "no",
  "refresh-timeout": "30 seconds",
  "refresh-timeout-secs": 30,
};

// Fonction pour remplacer les variables MikroTik dans les templates
function replaceMikrotikVars(content, customVars = {}, lang = defaultLanguage) {
  const vars = { ...mikrotikVars, ...customVars };
  let result = content;

  // Traitement des conditions if/else/endif de manière plus robuste
  result = result.replace(
    /\$\(if\s+([^)]+)\)([\s\S]*?)\$\(endif\)/g,
    (match, condition, block) => {
      const trimmedCondition = condition.trim();
      let conditionResult = false;

      // Gestion des conditions simples (ex: $(if chap-id))
      if (
        !trimmedCondition.includes("==") &&
        !trimmedCondition.includes("!=")
      ) {
        conditionResult = !!vars[trimmedCondition];
      } else {
        // Gestion des conditions avec opérateurs (ex: $(if logged-in == 'yes'))
        const [varName, operator, value] = trimmedCondition.split(
          /\s+(==|!=|>|<|>=|<=)\s+/
        );

        if (operator === "==") {
          // Gérer les comparaisons avec des chaînes vides
          const varValue = vars[varName];
          const compareValue = value.replace(/['"]/g, ""); // Supprimer les guillemets
          conditionResult = varValue === compareValue;
        } else if (operator === "!=") {
          const varValue = vars[varName];
          const compareValue = value.replace(/['"]/g, "");
          conditionResult = varValue !== compareValue;
        } else {
          conditionResult = !!vars[varName];
        }
      }

      if (conditionResult) {
        // Si la condition est vraie, traiter le bloc et supprimer les $(else)
        return block.replace(/\$\(else\)[\s\S]*$/g, "");
      } else {
        // Si la condition est fausse, supprimer le bloc jusqu'à $(else) et garder le reste
        const elseMatch = block.match(/\$\(else\)([\s\S]*)$/);
        return elseMatch ? elseMatch[1] : "";
      }
    }
  );

  // Traitement des conditions elif
  result = result.replace(
    /\$\(elif\s+([^)]+)\)([\s\S]*?)\$\(endif\)/g,
    (match, condition, block) => {
      const trimmedCondition = condition.trim();
      let conditionResult = false;

      if (
        !trimmedCondition.includes("==") &&
        !trimmedCondition.includes("!=")
      ) {
        conditionResult = !!vars[trimmedCondition];
      } else {
        const [varName, operator, value] = trimmedCondition.split(
          /\s+(==|!=|>|<|>=|<=)\s+/
        );

        if (operator === "==") {
          conditionResult = vars[varName] === value;
        } else if (operator === "!=") {
          conditionResult = vars[varName] !== value;
        } else {
          conditionResult = !!vars[varName];
        }
      }

      return conditionResult ? block : "";
    }
  );

  // Remplacer toutes les variables simples $(variable)
  result = result.replace(/\$\(([^)]+)\)/g, (match, varName) => {
    // Ignorer les conditions déjà traitées
    if (
      varName.startsWith("if ") ||
      varName.startsWith("elif ") ||
      varName === "endif" ||
      varName === "else"
    ) {
      return "";
    }

    // Remplacer par la valeur de la variable ou garder la variable si non trouvée
    const value = vars[varName];
    return value !== undefined ? value : match;
  });

  // Remplacer les clés de traduction {{key}}
  result = result.replace(/\{\{([^}]+)\}\}/g, (match, key) => {
    return translate(key, lang, vars);
  });

  return result;
}

// Middleware pour simuler le comportement du portail captif
app.use((req, res, next) => {
  // Ajouter des headers pour simuler MikroTik
  res.set({
    "X-Powered-By": "MikroTik RouterOS",
    "Cache-Control": "no-cache, no-store, must-revalidate",
    Pragma: "no-cache",
    Expires: "0",
  });
  next();
});

// Route principale - redirection vers login
app.get("/", (req, res) => {
  res.redirect("/login");
});

// Route pour changer de langue
app.get("/lang/:language", (req, res) => {
  const { language } = req.params;
  const referer = req.headers.referer || "/login";

  if (supportedLanguages.includes(language)) {
    res.cookie("lang", language, { maxAge: 365 * 24 * 60 * 60 * 1000 }); // 1 an
    res.redirect(`${referer}?lang=${language}`);
  } else {
    res.redirect(referer);
  }
});

// Route de connexion
app.get("/login", (req, res) => {
  const loginPath = path.join(__dirname, "login.html");
  const lang = getLanguage(req);

  // Définir le cookie de langue
  res.cookie("lang", lang, { maxAge: 365 * 24 * 60 * 60 * 1000 }); // 1 an

  fs.readFile(loginPath, "utf8", (err, data) => {
    if (err) {
      return res.status(500).send(translate("error.loginPageLoad", lang));
    }

    const customVars = {
      error: req.query.error || "",
      username: req.query.username || "",
      "logged-in": "no",
    };

    const processedContent = replaceMikrotikVars(data, customVars, lang);
    res.send(processedContent);
  });
});

// Route de traitement de la connexion
app.post("/login", (req, res) => {
  const { username, password } = req.body;
  const lang = getLanguage(req);

  // Simulation d'authentification
  if (username === "admin" && password === "admin") {
    res.redirect(`/status?logged=true&lang=${lang}`);
  } else if (username === "demo" && password === "demo") {
    res.redirect(`/status?logged=true&trial=true&lang=${lang}`);
  } else {
    const errorMsg = encodeURIComponent(
      translate("login.invalidCredentials", lang)
    );
    res.redirect(
      `/login?error=${errorMsg}&username=${encodeURIComponent(
        username
      )}&lang=${lang}`
    );
  }
});

// Route de statut
app.get("/status", (req, res) => {
  const statusPath = path.join(__dirname, "status.html");
  const lang = getLanguage(req);

  fs.readFile(statusPath, "utf8", (err, data) => {
    if (err) {
      return res.status(500).send(translate("error.statusPageLoad", lang));
    }

    const customVars = {
      "logged-in": req.query.logged === "true" ? "yes" : "no",
      trial: req.query.trial === "true" ? "yes" : "no",
      username: "demo_user",
      "login-by": req.query.trial === "true" ? "trial" : "password",
    };

    const processedContent = replaceMikrotikVars(data, customVars, lang);
    res.send(processedContent);
  });
});

// Route de déconnexion
app.get("/logout", (req, res) => {
  const logoutPath = path.join(__dirname, "logout.html");
  const lang = getLanguage(req);

  fs.readFile(logoutPath, "utf8", (err, data) => {
    if (err) {
      return res.status(500).send(translate("error.logoutPageLoad", lang));
    }

    const processedContent = replaceMikrotikVars(data, {}, lang);
    res.send(processedContent);
  });
});

// Route d'erreur
app.get("/error", (req, res) => {
  const errorPath = path.join(__dirname, "error.html");
  const lang = getLanguage(req);

  fs.readFile(errorPath, "utf8", (err, data) => {
    if (err) {
      return res.status(500).send(translate("error.errorPageLoad", lang));
    }

    const customVars = {
      error: req.query.error || translate("error.unknownError", lang),
    };

    const processedContent = replaceMikrotikVars(data, customVars, lang);
    res.send(processedContent);
  });
});

// Route API JSON
app.get("/api.json", (req, res) => {
  const customVars = {
    "logged-in": req.query.logged === "true" ? "yes" : "no",
  };

  const apiData = {
    captive: customVars["logged-in"] === "yes" ? false : true,
    "user-portal-url": "/login",
    "seconds-remaining": mikrotikVars["session-timeout-secs"],
    "bytes-remaining": mikrotikVars["remain-bytes-total"],
    "can-extend-session": true,
  };

  res.json(apiData);
});

// Route pour les autres pages HTML
app.get("/:page", (req, res) => {
  const page = req.params.page;
  const validPages = ["alogin", "rlogin", "radvert", "redirect"];

  if (validPages.includes(page)) {
    const pagePath = path.join(__dirname, `${page}.html`);
    fs.readFile(pagePath, "utf8", (err, data) => {
      if (err) {
        return res.status(404).send("Page not found");
      }

      const processedContent = replaceMikrotikVars(data);
      res.send(processedContent);
    });
  } else {
    res.status(404).send("Page not found");
  }
});

// Gestion des erreurs
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).send("Something broke!");
});

// Démarrage du serveur
app.listen(PORT, () => {
  console.log(
    `🚀 Serveur de portail captif MikroTik démarré sur le port ${PORT}`
  );
  console.log(`📱 Interface web: http://localhost:${PORT}`);
  console.log(`🔐 Page de connexion: http://localhost:${PORT}/login`);
  console.log(`📊 API JSON: http://localhost:${PORT}/api.json`);
  console.log("\n🔑 Comptes de test:");
  console.log("   - admin / admin (utilisateur normal)");
  console.log("   - demo / demo (utilisateur d'essai)");
  console.log("\n💡 Utilisez Ctrl+C pour arrêter le serveur");
});

module.exports = app;
