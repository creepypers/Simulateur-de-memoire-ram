![GitHub repo size](https://img.shields.io/github/repo-size/creepypers/Simulateur-de-memoire-ram)
![GitHub stars](https://img.shields.io/github/stars/creepypers/Simulateur-de-memoire-ram?style=social)
![GitHub license](https://img.shields.io/badge/license-Educational-blue)
# 🖥️ Simulateur de Gestion Mémoire

## 📋 Description

Ce projet implémente un **simulateur de gestion mémoire** complet en assembleur x64 (MASM) pour Windows. Il simule un système d'exploitation avec gestion de la RAM, mémoire virtuelle, et algorithme de swapping.

## ✨ Fonctionnalités

### 🔧 Gestion Mémoire
- **RAM simulée** : 16 KB de mémoire principale
- **Mémoire virtuelle** : 16 KB de stockage secondaire
- **Allocation dynamique** : Gestion automatique de l'espace mémoire
- **Swapping intelligent** : Algorithme de remplacement des programmes

### 📱 Gestion des Programmes
- **5 programmes** prédéfinis avec tailles variables
- **États multiples** : Fermé, En exécution, Swappé
- **Chargement intelligent** : Gestion automatique de l'espace disponible
- **Fermeture de programmes** : Libération des ressources

### 🔐 Contrôle d'Accès
- **Validation mémoire** : Vérification des adresses d'accès
- **Types d'accès** : Lecture et écriture contrôlées
- **Sécurité** : Protection contre les accès non autorisés

### 🖥️ Interface Utilisateur
- **Menu interactif** : Interface en ligne de commande
- **Affichage en temps réel** : État des programmes et de la mémoire
- **Gestion des erreurs** : Messages informatifs et gestion des exceptions

## 🏗️ Architecture

### Structure des Données
```
Programme (60 octets) :
├── Nom (15 octets)
├── Padding (5 octets)
├── Taille (4 octets)
├── Padding (4 octets)
└── État (32 octets)
```

### États des Programmes
- **F** : Fermé (non chargé)
- **E** : En exécution (en RAM)
- **S** : Swappé (en mémoire virtuelle)

### Gestion Mémoire
- **VirtualAlloc** : Allocation de segments mémoire
- **PAGE_READWRITE** : Permissions de lecture/écriture
- **MEM_COMMIT | MEM_RESERVE** : Réservation et engagement

## 🚀 Installation et Compilation

### Prérequis
- **Visual Studio** 2019 ou plus récent
- **Windows SDK** avec support x64
- **MASM** (Microsoft Macro Assembler)

### Compilation
1. Ouvrir `projetInfrastructure.sln` dans Visual Studio
2. Sélectionner la configuration **x64 Debug**
3. Compiler le projet (Ctrl+Shift+B)
4. L'exécutable sera généré dans `x64/Debug/`

### Exécution
```bash
cd x64/Debug
projetInfrastructure.exe
```

## 📖 Utilisation

### Menu Principal
```
=== MENU PRINCIPAL ===
1-5: Lancer un programme
6  : Demande d'accès mémoire
8  : Fermer un programme
9  : Voir l'état mémoire
0  : Quitter
```

### Options Disponibles

#### 1-5 : Lancer un Programme
- Charge le programme sélectionné en RAM
- Gère automatiquement l'espace disponible
- Effectue le swapping si nécessaire

#### 6 : Accès Mémoire
- Demande d'accès à une adresse spécifique
- Validation des permissions
- Support lecture/écriture

#### 8 : Fermer un Programme
- Libère les ressources mémoire
- Met à jour l'état du programme

#### 9 : État Mémoire
- Affichage détaillé de l'utilisation
- Localisation des programmes
- Statistiques RAM/Mémoire virtuelle

## 📁 Structure du Projet

```
projetInfrastructuretest/
├── Source.asm                 # Code source principal
├── programmes/                # Fichiers programmes
│   ├── programme1.txt        # 512 octets
│   ├── programme2.txt        # 1024 octets
│   ├── programme3.txt        # 2048 octets
│   ├── programme4.txt        # 5096 octets
│   └── programme5.txt        # 8048 octets
├── projetInfrastructure.sln   # Solution Visual Studio
├── projetInfrastructure.vcxproj # Projet Visual Studio
└── x64/Debug/                # Fichiers de compilation
    └── projetInfrastructure.exe
```

## 🔍 Détails Techniques

### Assembleur x64
- **Registres 64-bit** : Utilisation complète de l'architecture x64
- **Conventions d'appel** : Respect des standards Windows x64
- **Gestion de la pile** : Alignement et espace d'ombre corrects

### API Windows
- **VirtualAlloc** : Gestion mémoire système
- **CreateFileA/ReadFile** : Manipulation de fichiers
- **printf/scanf** : Entrées/sorties formatées

### Algorithmes
- **Swapping LRU** : Remplacement du plus grand programme
- **Allocation contiguë** : Gestion séquentielle de la mémoire
- **Validation d'adresses** : Vérification des limites

## 🧪 Tests et Validation

### Scénarios Testés
- ✅ Chargement de programmes
- ✅ Gestion de l'espace mémoire
- ✅ Algorithme de swapping
- ✅ Contrôle d'accès mémoire
- ✅ Fermeture de programmes
- ✅ Gestion des erreurs

### Validation Mémoire
- Vérification des adresses d'accès
- Contrôle des permissions
- Gestion des dépassements

## 🐛 Dépannage

### Problèmes Courants
1. **Erreur de compilation** : Vérifier la configuration x64
2. **Fichiers manquants** : S'assurer que le dossier `programmes/` existe
3. **Erreurs d'accès** : Vérifier les permissions Windows

### Logs et Debug
- Les erreurs sont affichées en temps réel
- Utiliser l'option 9 pour diagnostiquer l'état mémoire

## 🤝 Contribution

Ce projet est développé dans le cadre d'un cours d'infrastructure informatique. Les contributions sont les bienvenues !

### Comment Contribuer
1. Fork le projet
2. Créer une branche pour votre fonctionnalité
3. Commiter vos changements
4. Pousser vers la branche
5. Créer une Pull Request

## 📚 Ressources

### Documentation
- [MASM Reference](https://docs.microsoft.com/en-us/cpp/assembler/masm/)
- [Windows x64 Calling Convention](https://docs.microsoft.com/en-us/cpp/build/x64-calling-convention)
- [VirtualAlloc Documentation](https://docs.microsoft.com/en-us/windows/win32/api/memoryapi/nf-memoryapi-virtualalloc)

### Concepts
- Gestion mémoire des systèmes d'exploitation
- Algorithmes de remplacement (LRU, FIFO)
- Architecture x64 et assembleur
- API Windows système

## 📄 Licence

Ce projet est développé à des fins éducatives dans le cadre d'un cours universitaire.

## 👨‍💻 Auteur

Développé dans le cadre du cours d'infrastructure informatique.

---

⭐ **N'oubliez pas de mettre une étoile si ce projet vous a été utile !**
