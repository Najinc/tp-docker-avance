# WordPress + Keycloak (OpenID Connect)

Le conteneur WordPress est prêt côté réseau/HTTPS. Pour la délégation d’authentification vers Keycloak:

1. Installer le plugin WordPress `OpenID Connect Generic Client`.
2. Créer un client OIDC dans Keycloak (type `confidential`).
3. Reporter les valeurs dans `vm-app/.env` (variables `OIDC_*`).
4. Dans l’UI du plugin, renseigner:
   - Client ID = `${OIDC_CLIENT_ID}`
   - Client Secret = `${OIDC_CLIENT_SECRET}`
   - Scope = `${OIDC_SCOPE}`
   - Login Endpoint = `${OIDC_ENDPOINT_LOGIN}`
   - Userinfo Endpoint = `${OIDC_ENDPOINT_USERINFO}`
   - Token Endpoint = `${OIDC_ENDPOINT_TOKEN}`
   - End Session Endpoint = `${OIDC_ENDPOINT_LOGOUT}`

Redirect URI WordPress recommandée:

`https://wp.local/wp-admin/admin-ajax.php?action=openid-connect-authorize`

Exemple de configuration Keycloak: `vm-app/wordpress/oidc/keycloak-client-template.json`.
