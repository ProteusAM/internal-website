/* Modèle de configuration pour le DÉVELOPPEMENT LOCAL.
   1. Copiez ce fichier en « config.local.js » (même dossier). Ce fichier est ignoré par Git.
   2. Remplacez les valeurs par celles de votre projet Supabase de DEV
      (Project Settings → API : Project URL + clé « publishable »).
   3. Ajoutez l'adresse du projet de dev à la balise Content-Security-Policy de index.html
      (connect-src : https://<ref-dev>.supabase.co et wss://<ref-dev>.supabase.co).
   Il n'est chargé qu'en local (localhost / 127.0.0.1), jamais sur le site publié.
   NE METTEZ JAMAIS ICI la clé secrète (sb_secret_…) ni « service_role ». */
window.PROTEUS_CONFIG = {
  supabaseUrl: "https://VOTRE-PROJET-DEV.supabase.co",
  supabaseAnonKey: "sb_publishable_REMPLACER_PAR_LA_CLE_DU_PROJET_DEV"
};
console.info("[ProteusBoard] Environnement DEV :", window.PROTEUS_CONFIG.supabaseUrl);
