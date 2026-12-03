# Mtandao Ticket

Application qui fonctionne comme Mikhmon : elle pilote le hotspot MikroTik d'une wifi zone
depuis un téléphone Android (ou un ordinateur Windows ou macOS), sans serveur PHP ni WinBox. Elle parle
directement à l'API RouterOS (port 8728, ou 8729 en SSL).

**État du projet : en essai réel, compléments en cours** (voir le [plan de construction](docs/plan-de-construction.md)).
Le [cahier des charges](docs/cahier-des-charges.md) est validé (3 novembre 2026). Un premier essai sur un vrai
routeur a réussi le 3 novembre 2026 ; les scripts du routeur (ventes, expiration) et plusieurs compléments récents
restent à valider sur un vrai routeur (voir « Ce qui reste à valider »).

## Fonctions

**Tickets et ventes**
- **Routeurs** : plusieurs connexions enregistrées (mot de passe dans le stockage sécurisé), test de connexion, vérification du certificat SSL.
- **Profils** : débit, appareils simultanés, prix en FC, limite de temps (dès la première connexion), limite de données, validité en jours, lien à l'appareil.
- **Générer** des tickets (1 à 500) : préfixe, longueur, chiffres/lettres, code unique ou utilisateur + mot de passe ; ticket sur mesure et vente rapide (WhatsApp, SMS).
- **PDF** : A4 en 2, 3 ou 4 colonnes ou rouleau 58/80 mm, logo, titre, QR facultatif, aperçu, partage et impression.
- **Lots** et **utilisateurs** : retrouver, réimprimer, supprimer, prolonger, désactiver, remettre à zéro ; recherche d'un ticket.
- **Ventes** : par jour, mois ou période, histogramme, comparaison, annulation, export PDF et Excel ; clôture de caisse et bénéfice net.
- À l'expiration, le ticket est **supprimé** du routeur (choix voulu, pour garder le routeur propre).

**Réseau et supervision**
- **Actifs**, déconnexion, « qui consomme le plus » (ralentir ou bloquer), bande passante partagée et par ticket, limite de connexions par appareil.
- **Abus** : tickets partagés, gros consommateurs, appareils bloqués.
- **Hôtes, liaisons IP et cookies** du hotspot : voir les appareils, ajouter une liaison sans authentification ou bloquée, supprimer.
- **Pages du hotspot** : modifier `login.html`, `status.html`… avec copie automatique de l'original (petites pages : 4 000 octets au plus) ; **annonce du jour** en haut de la page de connexion.
- **Surveillance** : processeur, mémoire, trafic en direct, journal, appareils DHCP.
- **Installateur de hotspot** pour équiper un routeur neuf, avec annulation.

**Sécurité et confort**
- Verrouillage par code et biométrie, alerte de stock bas, notification permanente et widget Android.
- Sauvegarde des profils (JSON) et du routeur (`.backup` + `.rsc`), sauvegarde automatique planifiée.

**Cloud (en cours)** : connexion Supabase et choix du site, mode local toujours disponible,
[file de synchronisation hors ligne](docs/synchronisation-hors-ligne.md) écrite mais pas encore branchée aux ventes et tickets.

Non prévus : langues autres que le français, rôle vendeur, impression Bluetooth directe sur imprimante thermique,
alertes poussées hors de l'application. VPN intégré : V3.

## Ce qui reste à valider

Le faux routeur des tests ne fait pas tourner les scripts RouterOS. À essayer sur un vrai routeur : l'expiration
en jours calendaires (test T9), le QR scanné, l'impression sur rouleau, et les écrans récents (hôtes, liaisons IP,
cookies, pages du hotspot, bande passante par ticket).

## Accès

- À distance : si « Back to Home » de MikroTik est installé et connecté sur le téléphone (routeur en RouterOS 7.11 ou plus).
- Sinon : uniquement connecté au wifi du routeur, comme Mikhmon.
- Toutes les versions de RouterOS (6 et 7) sont visées.

## Mise en route

Prérequis : Flutter récent (3.33 ou plus) et Android Studio / SDK Android.

```bash
cd mtandao-ticket-app
flutter create --org cd.xsoftdesign --project-name mtandao_ticket --platforms android .
```

Cette commande génère le dossier `android/` sans toucher à `lib/`, `pubspec.yaml` ni `test/`.
Ensuite, **ajoutez la permission Internet** dans `android/app/src/main/AndroidManifest.xml`,
juste avant la balise `<application` :

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(Sans elle, l'application fonctionne en debug mais ne se connecte pas en release.)

`flutter_secure_storage` demande `minSdkVersion 23` : dans `android/app/build.gradle(.kts)`,
mettez `minSdk = 23` si ce n'est pas déjà le cas.

```bash
flutter pub get
dart run flutter_launcher_icons   # icône de l'app (logo A)
flutter analyze
flutter test
flutter run                 # téléphone branché en USB
flutter build apk --release # APK dans build/app/outputs/flutter-apk/
```

## Préparer le MikroTik

1. Activer l'API : `/ip service enable api` (ou `api-ssl` pour le port 8729).
2. Créer, de préférence, un utilisateur dédié (groupe `write`, sans `policy`/`sensitive` inutiles)
   plutôt que d'utiliser `admin`.
3. Si vous passez par le VPN « Back to Home », vérifiez que le service `api` accepte les
   connexions venant du réseau du VPN (`/ip service print`, colonne *address* vide ou incluant
   le sous-réseau du VPN), et utilisez comme adresse l'IP **locale** du routeur (ex. 192.168.88.1).
4. Ne laissez jamais l'API ouverte côté WAN.

## Comment les ventes sont comptées

Chaque profil créé par l'application contient un script **on-login**. À la **première**
connexion d'un ticket (commentaire `vc-…` ou `up-…`), le routeur :

1. écrit une ligne dans `/system script` (commentaire `mikhmon`) au format
   `date-|-heure-|-utilisateur-|-prix-|-ip-|-mac-|-durée-|-profil-|-commentaire` ;
2. renomme le commentaire du ticket en `used-…` pour qu'il ne soit pas recompté.

Le rapport lit ces lignes. Les profils créés **hors de l'application** (WinBox, autre Mikhmon)
n'ont pas ce script : leurs ventes ne sont pas comptées ici. Ouvrez-les dans l'onglet
*Profils* et enregistrez-les pour ajouter le script.

La durée d'un ticket est pour l'instant appliquée avec `limit-uptime` (temps de connexion cumulé,
mesuré par RouterOS). L'expiration en jours calendaires depuis la première connexion (F19) reste à
écrire.

## Structure

```
lib/routeros/api_client.dart     protocole API (encodage, lecture, login, reconnexion)
lib/services/mikhmon_service.dart  profils, tickets, actifs, ventes
lib/services/voucher_pdf.dart    PDF des tickets
lib/screens/                     écrans
test/                            tests (faux routeur dans test/support/fake_router.dart)
```

## Versions de test

Les versions de test sont publiées sur la page des releases :
https://github.com/chadracklonde/mtandao-ticket-app/releases
GitHub Actions les construit quand le message d'un commit contient `[apk]` (Android) ou `[desktop]` (Windows et macOS).


## Synchronisation hors ligne

- [File locale de synchronisation](docs/synchronisation-hors-ligne.md) — outbox persistante, événements idempotents, accusés et reprise.

## Documentation des projets associés

- [Cahier des charges Mtandao Ticket](docs/cahier-des-charges.md) — périmètre mobile local et articulation Cloud/Gateway.
- [Cahier des charges Mtandao Cloud](https://github.com/chadracklonde/mtandao-cloud/blob/main/docs/cahier-des-charges.md).
- [Cahier des charges Mtandao Gateway](https://github.com/chadracklonde/mtandao-gateway/blob/main/docs/cahier-des-charges.md).

Mtandao Ticket conserve son périmètre local ; les fonctions Cloud et Gateway sont des composants associés, livrés selon leurs propres phases.
