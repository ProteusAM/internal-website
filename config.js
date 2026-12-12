/* Configuration ProteusBoard — projet Supabase de l'antenne.
   La clé « publishable » est faite pour être publique : la sécurité vient des
   règles d'accès de la base (supabase/schema.sql).
   NE METTEZ JAMAIS ICI la clé secrète (sb_secret_…) ni « service_role ». */
window.PROTEUS_CONFIG = {
  supabaseUrl: "https://sqlivwjmyhigwkvpgosa.supabase.co",
  supabaseAnonKey: "sb_publishable_TLcwUR73UhFG844NR6bEFA_zOWOZ4Au"
};

/* Environnement de développement : en local (localhost, 127.0.0.1 ou fichier ouvert
   directement), on charge config.local.js s'il existe. Il remplace les valeurs
   ci-dessus par celles du projet Supabase de DEV. Ce fichier est ignoré par Git :
   voir config.local.example.js et la section « Développement local » du README. */
(function () {
  var h = location.hostname;
  if (location.protocol === "file:" || h === "localhost" || h === "127.0.0.1") {
    document.write('<script src="config.local.js"><\/script>');
  }
})();
