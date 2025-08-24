option casemap:none
includelib ucrt.lib
includelib legacy_stdio_definitions.lib

extrn VirtualAlloc: PROC
extrn ExitProcess: PROC
extrn printf: PROC
extrn scanf: PROC
extrn CreateFileA: PROC
extrn ReadFile: PROC
extrn CloseHandle: PROC
extrn GetLastError: PROC

.data
    ; Variables pour l'allocation mémoire
    segmentSizeRAM dq 16384    ; Taille pour la RAM simulée (16 KB)
    segmentSizeMV dq 16384     ; Taille pour la mémoire virtuelle (16 KB)
    protectType dq 04h         ; PAGE_READWRITE (lecture/écriture)
    ramUsed dq 0              ; Nombre d'octets utilisés en RAM

    ; Messages systèmes
    fmtStringRAM db "Adresse de la RAM simulee: %016Xh", 10, 0
    fmtStringMV db "Adresse de la memoire virtuelle : %016Xh", 10, 0

    ; États des programmes
    STATE_FERME      db "Ferme", 0, 26 dup(0)            ; 32 octets au total
    STATE_EXECUTION  db "En execution", 0, 19 dup(0)      ; 32 octets au total
    STATE_SWAPPE     db "Swappe", 0, 25 dup(0)           ; 32 octets au total

    ; Identifiants d'état
    STATE_ID_FERME      equ 'F'
    STATE_ID_EXECUTION  equ 'E'
    STATE_ID_SWAPPE     equ 'S'

    ; Structure des programmes (60 octets par entrée)
    programmes db "programme1.txt", 0    ; Nom (15 octets)
              db 5 dup(0)               ; Padding (5 octets)
              dd 512                    ; Taille (4 octets)
              dd 0                      ; Padding (4 octets)
              db "Ferme", 0            ; État (32 octets avec padding)
              db 26 dup(0)             ; Padding état

              db "programme2.txt", 0    
              db 5 dup(0)               
              dd 1024                   
              dd 0                      
              db "Ferme", 0            
              db 26 dup(0)             

              db "programme3.txt", 0    
              db 5 dup(0)               
              dd 2048                   
              dd 0                      
              db "Ferme", 0            
              db 26 dup(0)             

              db "programme4.txt", 0    
              db 5 dup(0)               
              dd 5096                   
              dd 0                      
              db "Ferme", 0            
              db 26 dup(0)             

              db "programme5.txt", 0    
              db 5 dup(0)               
              dd 8048                   
              dd 0                      
              db "Ferme", 0            
              db 26 dup(0)             

    ENTRY_SIZE equ 60                  ; Taille totale d'une entrée

    ; Messages d'erreur
    errOpenFile    db "ERREUR: Impossible d'ouvrir le fichier", 10, 0
    errReadFile    db "ERREUR: Impossible de lire le fichier", 10, 0
    errNoSpace     db "ERREUR: Pas assez d'espace en RAM", 10, 0
    errNotLoaded   db "ERREUR: Ce programme n'est pas charge.", 10, 0
    errInvalidAccess db "Type d'acces invalide", 10, 0

    ; Constantes pour CreateFileA
    GENERIC_READ    equ 80000000h
    FILE_SHARE_READ equ 1
    OPEN_EXISTING   equ 3
    FILE_ATTRIBUTE_NORMAL equ 80h

    ; Interface utilisateur
    menuPrompt db 10, "=== MENU PRINCIPAL ===", 10
              db "1-5: Lancer un programme", 10
              db "6  : Demande d'acces memoire", 10
              db "8  : Fermer un programme", 10
              db "9  : Voir l'etat memoire", 10
              db "0  : Quitter", 10
              db "Choix > ", 0

    ; Formats d'entrée/sortie
    formatScanf db "%d", 0
    formatHex db "%llx", 0
    choixNum dd 0
    invalidChoice db 10, "ERREUR: Choix invalide. Veuillez choisir une option valide.", 10, 0

    ; Affichage des informations
    headerFmt db 10, "=== LISTE DES PROGRAMMES ===", 10
             db "Nom             Taille    Statut", 10
             db "----------------------------------------", 10, 0
    progLineFmt db "%-15s %-9d %s", 10, 0

    ; Messages d'état mémoire
    memInfoHeader db 10, "=== INFORMATION MEMOIRE ===", 10
                 db "----------------------------------------", 10, 0
    ramInfo db "RAM", 10
           db "  Debut:  %016Xh", 10
           db "  Fin:    %016Xh", 10, 0
    mvInfo db 10, "MEMOIRE VIRTUELLE", 10
          db "  Debut:  %016Xh", 10
          db "  Fin:    %016Xh", 10, 0

    ; Gestion des fichiers
    handle_fichier dq -1
    buffer_lecture db 1024 dup(0)
    bytes_io dd 0
    basePath db "C:\Users\Administrateur\Desktop\projetInfrastructuretest\programmes\", 0
    fullPath db 256 dup(0)

    ; Messages pour l'accès mémoire
    accessGranted     db "ACCES AUTORISE: Programme %d, Adresse %016Xh, Type: %s", 10, 0
    accessDenied     db "ACCES REFUSE: Programme %d, Adresse %016Xh, Type: %s", 10
                 db "Raison: %s", 10, 0
    readStr          db "Lecture", 0
    writeStr         db "Ecriture", 0
    addrPrompt       db "Adresse memoire (en hexadecimal) > ", 0
    accessTypePrompt db "Type d'acces (1=lecture, 2=ecriture) > ", 0
    memAccessPrompt    db 10, "=== DEMANDE D'ACCES MEMOIRE ===", 10
                      db "Programme (1-5) > ", 0

    ; Variables pour l'accès mémoire
    memRequest       dq 0    ; Adresse demandée
    accessType       dd 0    ; Type d'accès (1=lecture, 2=write)
    programNum       dd 0    ; Numéro du programme (1-5)

    ; Messages d'erreur et d'information
    errOutOfBounds   db "Adresse hors limites du programme", 0
    msg_contenu      db "Contenu du fichier:", 10, "%s", 10, 0
    msg_erreur_lecture db "Erreur de lecture (code %d)", 10, 0

    ; Messages pour l'interface utilisateur
    closePrompt      db 10, "=== FERMETURE DE PROGRAMME ===", 10
                 db "Entrez le numero du programme (1-5) > ", 0
    closeSuccess     db "Programme ferme avec succes!", 10, 0

    ; Messages d'état mémoire
    ramUsageInfo     db "RAM Usage:     %d bytes utilise sur %d bytes au total", 10, 0
    mvUsageInfo      db "Virtual Usage: %d bytes utilise sur %d bytes au total", 10, 0

    ; Messages de localisation
    memLocHeader     db 10, "=== LOCALISATION DES PROGRAMMES ===", 10
                 db "----------------------------------------", 10, 0
    progLocFmt       db "Programme %d: %s", 10
                 db "  Statut: %s", 10
                 db "  Adresse: %016Xh", 10, 0
    inRAMStr         db "En RAM", 0
    inVMStr          db "En Memoire Virtuelle", 0
    notLoadedStr     db "Non charge", 0

    ; Séparateurs et formatage
    progSepLine      db 10, "----------------------------------------", 10, 0

    ; Constantes pour les types d'accès mémoire
    MEM_READ         equ 1
    MEM_WRITE        equ 2

.code
main PROC
    ; Premier appel VirtualAlloc (16 Ko)
    mov rcx, 0 
    mov rdx, segmentSizeRAM
    mov r8, 3000h        ; MEM_COMMIT | MEM_RESERVE
    mov r9, protectType  ; PAGE_READWRITE

    sub rsp, 40 
    call VirtualAlloc
    add rsp, 40

    test rax, rax
    jz allocation_failed
    mov rbx, rax        ; Sauvegarder l'adresse de base de la RAM

    lea rcx, fmtStringRAM
    mov rdx, rax
    sub rsp, 40
    call printf
    add rsp, 40

    ; Deuxième appel VirtualAlloc (16 Ko)
    mov rcx, 0 
    mov rdx, segmentSizeMV
    mov r8, 3000h 
    mov r9, protectType

    sub rsp, 40 
    call VirtualAlloc
    add rsp, 40

    test rax, rax
    jz allocation_failed
    mov rsi, rax        ; Sauvegarder l'adresse de base de la MV

    lea rcx, fmtStringMV
    mov rdx, rax
    sub rsp, 40
    call printf
    add rsp, 40

    ; Afficher l'état initial des programmes
    lea rcx, programmes
    sub rsp, 40
    call afficherProgrammes
    add rsp, 40

menu_loop:
    ; Afficher le menu principal
    lea rcx, menuPrompt
    sub rsp, 40
    call printf
    add rsp, 40
    
    ; Lire le choix de l'utilisateur
    lea rcx, formatScanf     
    lea rdx, choixNum        
    sub rsp, 40
    call scanf
    add rsp, 40
    
    ; Traiter le choix
    mov eax, dword ptr [choixNum]
    
    ; Vérifier si demande d'accès mémoire (option 6)
    cmp eax, 6
    jne check_close_program
    
    sub rsp, 40
    call handleMemoryAccess
    add rsp, 40
    jmp menu_loop

check_close_program:
    ; Vérifier l'option 8 (fermeture de programme)
    cmp eax, 8
    jne check_memory_status
    
    sub rsp, 32               ; Alignement correct de la pile
    call handleCloseProgram
    add rsp, 32
    
    jmp menu_loop

check_memory_status:
    ; Vérifier si l'utilisateur veut voir l'état mémoire (choix = 9)
    cmp eax, 9
    jne check_exit
    
    ; Afficher les informations mémoire
    push rax
    sub rsp, 32
    call displayMemoryInfo
    add rsp, 32
    pop rax
    jmp menu_loop

check_exit:
    ; Vérifier si l'utilisateur veut quitter (choix = 0)
    test eax, eax
    jz exit_program
    
    ; Vérifier si le choix est valide (entre 1 et 5)
    cmp eax, 1
    jl invalid_input
    cmp eax, 5
    jg invalid_input
    
    ; Calculer l'offset du programme choisi
    dec eax                  ; Convertir 1-5 en 0-4
    mov ecx, ENTRY_SIZE
    mul ecx                  ; eax = (choix-1) * ENTRY_SIZE
    
    ; Charger le programme
    lea rcx, programmes
    add rcx, rax            ; Pointer vers le programme choisi
    sub rsp, 40
    call chargerProgramme
    add rsp, 40
    
    ; Afficher l'état mis à jour
    lea rcx, programmes
    sub rsp, 40
    call afficherProgrammes
    add rsp, 40
    
    jmp menu_loop

invalid_input:
    lea rcx, invalidChoice
    sub rsp, 40
    call printf
    add rsp, 40
    jmp menu_loop

exit_program:
    mov rcx, 0
    sub rsp, 40
    call ExitProcess
    add rsp, 40

allocation_failed:
    mov rcx, 0
    sub rsp, 40
    call ExitProcess
    add rsp, 40
main ENDP

afficherProgrammes PROC
    push rbp
    mov rbp, rsp
    push rbx
    mov rbx, rcx        ; Sauvegarder le pointeur vers les programmes

    ; Afficher d'abord l'en-tête
    sub rsp, 40
    lea rcx, headerFmt
    call printf
    add rsp, 40

    mov r12, 5          ; Compteur pour les 5 programmes

AfficherBoucle:
    test r12, r12
    jz FinAffichage

    sub rsp, 40         ; Alignement de la pile
    
    lea rcx, progLineFmt    ; Chaîne de format
    mov rdx, rbx            ; Nom du programme (début de l'entrée)
    mov r8d, dword ptr [rbx + 20]   ; Taille (après le nom padé)
    lea r9, [rbx + 28]     ; État (après le nom et la taille)
    
    call printf
    add rsp, 40

    add rbx, ENTRY_SIZE     ; Passer à l'entrée suivante
    dec r12
    jnz AfficherBoucle

FinAffichage:
    pop rbx
    pop rbp
    ret
afficherProgrammes ENDP

chargerProgramme PROC
    push rbp
    mov rbp, rsp
    sub rsp, 32
    
    ; Sauvegarder les registres
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14
    push r15
    
    mov r12, rcx    ; Sauvegarder le pointeur du programme
    
    ; Vérifier si le programme est déjà en cours d'exécution
    cmp byte ptr [r12 + 28], STATE_ID_EXECUTION
    je deja_en_cours
    
    ; Vérifier si le programme est déjà swappé
    cmp byte ptr [r12 + 28], STATE_ID_SWAPPE
    je deja_swappe
    
    ; 1. Vérifier l'espace disponible en RAM
    mov rax, segmentSizeRAM
    sub rax, ramUsed
    mov ecx, dword ptr [r12 + 20]  ; Taille du programme
    cmp rax, rcx
    jge charger_en_ram        ; Si assez d'espace, charger directement
    
    ; Si on arrive ici, pas assez d'espace
    push rcx                  ; Sauvegarder la taille nécessaire
    sub rsp, 32              ; Aligner la pile pour printf
    lea rcx, errNoSpace
    call printf
    add rsp, 32
    pop rcx                  ; Restaurer la taille nécessaire
    
    ; Pas assez d'espace, vérifier si on peut swapper
    lea rcx, programmes
    mov edx, 5              ; Nombre de programmes à vérifier
    
check_for_swappable:
    cmp byte ptr [rcx + 28], 'E'  ; Vérifier si en cours d'exécution
    je faire_swapping_reel     ; Si oui, on peut essayer le swapping
    add rcx, ENTRY_SIZE
    dec edx
    jnz check_for_swappable
    
    xor rax, rax            ; Retourner échec
    jmp charger_exit

charger_en_ram:
    ; Calculer la position en RAM
    mov r14, rbx            ; Adresse de base RAM
    add r14, ramUsed        ; Position de chargement en RAM
    
    ; Charger le fichier
    mov rcx, r12           ; Nom du programme
    sub rsp, 40
    call LireFichier
    add rsp, 40
    
    ; Vérifier si la lecture du fichier a reussi
    test rax, rax
    jz charger_exit        ; Si fail, exit
    
    ; Vérifier une dernière fois l'espace disponible
    mov rax, segmentSizeRAM
    sub rax, ramUsed
    mov ecx, dword ptr [bytes_io]
    cmp rax, rcx
    jl pas_assez_espace
    
    ; Copier le contenu dans la RAM
    mov rsi, offset buffer_lecture
    mov rdi, r14           ; Position en RAM
    mov ecx, dword ptr [bytes_io]
    rep movsb
    
    ; Mettre à jour l'etat du programme
    lea rsi, STATE_EXECUTION    ; Chaîne source
    lea rdi, [r12 + 28]        ; Destination dans l'entree du programme
    mov ecx, 32                ; Longueur a copier (y compris le padding)
    rep movsb
    
    ; Mettre à jour l'utilisation de la RAM
    mov eax, dword ptr [r12 + 20]  ; Utiliser la taille déclarée du programme
    add ramUsed, rax
    
    jmp charger_exit

faire_swapping_reel:
    ; Essayer de swapper un programme
    sub rsp, 40
    call swapProgram       
    add rsp, 40
    
    ; Vérifier si le swapping a reussi
    test rax, rax
    jnz pas_assez_espace        ; Si le swap a échoué
    
    ; Vérifier à nouveau l'espace disponible
    mov rax, segmentSizeRAM
    sub rax, ramUsed
    mov ecx, dword ptr [r12 + 20]  ; Taille du programme
    cmp rax, rcx
    jl pas_assez_espace         ; Toujours pas assez d'espace
    
    ; Essayer de charger de nouveau
    jmp charger_en_ram

pas_assez_espace:
    ; Afficher le message d'erreur "pas assez d'espace"
    sub rsp, 32             ; Aligner la pile
    lea rcx, errNoSpace
    call printf
    add rsp, 32
    
    xor rax, rax            ; Retourner 0 pour indiquer l'échec
    jmp charger_exit

deja_en_cours:
    ; Le programme est déjà en cours d'exécution
    mov rax, 2            ; Code spécial pour "déjà en cours"
    jmp charger_exit

deja_swappe:
    ; Le programme est swappé, on doit le ramener en RAM
    
    ; Vérifier l'espace disponible en RAM
    mov rax, segmentSizeRAM
    sub rax, ramUsed
    mov ecx, dword ptr [r12 + 20]  ; Taille du programme à ramener
    cmp rax, rcx
    jge swap_in_direct   ; Si assez d'espace, ramener directement
    
    ; Pas assez d'espace, chercher un programme à swapper
    push rcx            ; Sauvegarder la taille nécessaire
    sub rsp, 32
    call swapProgram    ; Essayer de swapper un autre programme
    add rsp, 32
    pop rcx
    
    test rax, rax
    jnz pas_assez_espace  ; Si le swap a échoué
    
    ; Vérifier à nouveau l'espace
    mov rax, segmentSizeRAM
    sub rax, ramUsed
    cmp rax, rcx
    jl pas_assez_espace
    
swap_in_direct:
    ; Calculer la position en RAM
    mov r14, rbx            ; Adresse de base RAM
    add r14, ramUsed        ; Position de chargement en RAM
    
    ; Copier depuis la mémoire virtuelle vers la RAM
    mov rsi, rsi            ; Source = MV (déjà dans rsi)
    mov rdi, r14           ; Destination = RAM
    mov ecx, dword ptr [r12 + 20]  ; Taille à copier
    rep movsb
    
    ; Mettre à jour l'état du programme
    lea rsi, STATE_EXECUTION    ; Nouvelle chaîne d'état
    lea rdi, [r12 + 28]        ; Destination dans l'entrée du programme
    mov ecx, 32                ; Longueur à copier (avec padding)
    rep movsb
    
    ; Mettre à jour l'utilisation de la RAM
    mov eax, dword ptr [r12 + 20]
    add ramUsed, rax
    
    mov rax, 1                 ; Retourner succès
    jmp charger_exit

charger_exit:
    ; Restaurer les registres
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    
    mov rsp, rbp
    pop rbp
    ret
chargerProgramme ENDP

; La procedure de swap
swapProgram PROC
    push rbp
    mov rbp, rsp
    sub rsp, 48
    
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14
    
    ; Trouver un programme à swapper
    lea r12, programmes           ; Premier programme
    xor r13, r13                 ; Compteur pour le plus grand programme
    mov r14, -1                  ; Index du plus grand programme
    mov ecx, 5                   ; Nombre de programmes
    
chercher_swap:
    cmp byte ptr [r12 + 28], 'E'  ; Chercher "En cours d'execution"
    jne next_prog
    
    ; Comparer la taille avec le plus grand trouvé
    mov eax, dword ptr [r12 + 20]  ; Taille du programme actuel
    cmp eax, r13d
    jle next_prog
    
    ; Nouveau plus grand programme trouvé
    mov r13d, eax                  ; Sauvegarder la taille
    mov r14, r12                   ; Sauvegarder le pointeur
    
next_prog:
    add r12, ENTRY_SIZE
    loop chercher_swap
    
    ; Vérifier si on a trouvé un programme à swapper
    cmp r14, -1
    je swap_failed
    
    ; R14 pointe maintenant vers le plus grand programme en RAM
    mov r12, r14                   ; Programme à swapper
    mov r13d, dword ptr [r12 + 20] ; Taille du programme
    
    ; Calculer l'adresse source en RAM
    mov rdi, rbx                   ; Base de la RAM
    mov r14d, dword ptr [r12 + 20] ; Taille du programme
    mov r15, ramUsed               ; Sauvegarder l'utilisation actuelle de la RAM
    
    ; Trouver la position en RAM
    mov rax, r15
    sub rax, r14                   ; Calculer la position correcte
    add rdi, rax                   ; Adresse source en RAM
    
    ; Copier vers la mémoire virtuelle
    mov rsi, rdi                   ; Source = RAM
    mov rdi, rsi                   ; Destination en MV
    mov rcx, r14                   ; Taille à copier
    rep movsb
    
    ; Mettre à jour le statut du programme
    lea rsi, STATE_SWAPPE          ; Source string
    lea rdi, [r12 + 28]            ; Destination in program entry
    mov ecx, 32                    ; Length to copy (including padding)
    rep movsb
    
    ; Mettre à jour ramUsed
    sub ramUsed, r14               ; Mettre à jour l'utilisation de la RAM avec la taille sauvegardée
    
    xor rax, rax                   ; Retourner succès
    jmp swap_exit
    
swap_failed:
    mov rax, 1                     ; Retourner échec (1 pour indiquer l'échec)
    
swap_exit:
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    
    mov rsp, rbp
    pop rbp
    ret
swapProgram ENDP

LireFichier PROC
    push rbp
    mov rbp, rsp
    sub rsp, 80         

    ; Sauvegarder les registres
    push rbx
    push rsi
    push rdi
    push r12
    mov r12, rcx        ; Sauvegarder le pointeur du programme

    ; Construire le chemin complet
    lea rdi, fullPath
    lea rsi, basePath
    
    ; Copier le chemin de base
copy_base:
    mov al, byte ptr [rsi]
    mov byte ptr [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz copy_base
    
    dec rdi             ; Reculer d'un caractère pour remplacer le caractère nul
    
    ; Copier le nom du fichier
    mov rsi, rcx        ; Nom du fichier
copy_name:
    mov al, byte ptr [rsi]
    mov byte ptr [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz copy_name

    ; Ouvrir le fichier
    sub rsp, 48
    lea rcx, fullPath
    mov rdx, GENERIC_READ
    mov r8, FILE_SHARE_READ
    xor r9, r9
    mov qword ptr [rsp+32], OPEN_EXISTING
    mov qword ptr [rsp+40], FILE_ATTRIBUTE_NORMAL
    call CreateFileA
    add rsp, 48

    cmp rax, -1
    je erreur_lecture

    mov [handle_fichier], rax

    ; Lire le contenu du fichier
    sub rsp, 48
    mov rcx, [handle_fichier]
    lea rdx, buffer_lecture
    mov r8, 1023        ; Taille maximale à lire
    lea r9, bytes_io
    mov qword ptr [rsp+32], 0
    call ReadFile
    add rsp, 48

    test rax, rax
    jz erreur_lecture_et_fermeture

    ; Ajouter le terminateur nul
    mov eax, [bytes_io]
    mov byte ptr [buffer_lecture + rax], 0

    ; Afficher le contenu
    sub rsp, 32
    lea rcx, [msg_contenu]
    lea rdx, [buffer_lecture]
    call printf
    add rsp, 32

    ; Fermer le fichier
    mov rcx, [handle_fichier]
    call CloseHandle
    mov [handle_fichier], -1

    mov rax, 1          ; Succès
    jmp fin_lecture

erreur_lecture_et_fermeture:
    mov rcx, [handle_fichier]
    call CloseHandle
    mov [handle_fichier], -1

erreur_lecture:
    call GetLastError
    mov rdx, rax
    lea rcx, [msg_erreur_lecture]
    call printf
    xor rax, rax        ; Erreur

fin_lecture:
    pop r12
    pop rdi
    pop rsi
    pop rbx
    mov rsp, rbp
    pop rbp
    ret
LireFichier ENDP

; La fonction d'affichage
displayMemoryInfo PROC
    push rbp
    mov rbp, rsp
    sub rsp, 80                   ; Espace pour l'espace d'ombre et les paramètres

    ; Sauvegarder les registres que nous utiliserons
    push rbx
    push rsi
    push rdi
    push r12

    ; Afficher l'en-tête
    lea rcx, memInfoHeader
    sub rsp, 32
    call printf
    add rsp, 32

    ; Afficher les limites de la RAM
    lea rcx, ramInfo
    mov rdx, rbx                    ; Adresse de début de la RAM
    mov r8, rbx
    add r8, qword ptr [segmentSizeRAM]  ; Adresse de fin de la RAM
    sub rsp, 32
    call printf
    add rsp, 32

    ; Afficher l'utilisation de la RAM 
    lea rcx, ramUsageInfo
    mov rdx, ramUsed               ; Utilisation actuelle
    mov r8, qword ptr [segmentSizeRAM] ; Taille totale de la RAM
    sub rsp, 32
    call printf
    add rsp, 32

    ; Afficher les limites de la mémoire virtuelle
    lea rcx, mvInfo
    mov rdx, rsi                   ; Adresse de début de la mémoire virtuelle
    mov r8, rsi
    add r8, qword ptr [segmentSizeMV]  ; Adresse de fin de la mémoire virtuelle
    sub rsp, 32
    call printf
    add rsp, 32

    ; Calculer l'utilisation de la mémoire virtuelle
    xor r12, r12                   ; Compteur d'utilisation MV
    lea rdi, programmes            ; Pointeur vers le tableau des programmes
    mov ecx, 5                     ; Nombre de programmes à vérifier

count_vm_loop:
    cmp byte ptr [rdi + 28], 'S'   ; Vérifier si le programme est swappé
    jne next_vm_prog
    mov eax, dword ptr [rdi + 20]  ; Obtenir la taille du programme
    add r12, rax                   ; Ajouter à l'utilisation MV

next_vm_prog:
    add rdi, ENTRY_SIZE
    dec ecx
    jnz count_vm_loop

    ; Afficher l'utilisation de la MV (sans pourcentage)
    lea rcx, mvUsageInfo
    mov rdx, r12                   ; Utilisation actuelle de la MV
    mov r8, qword ptr [segmentSizeMV] ; Taille totale de la MV
    sub rsp, 32
    call printf
    add rsp, 32

    ; Afficher le séparateur et la liste des programmes
    lea rcx, progSepLine
    sub rsp, 32
    call printf
    add rsp, 32

    ; Appeler l'affichage des emplacements des programmes
    sub rsp, 32
    call displayProgramLocations
    add rsp, 32

    ; Restaurer les registres
    pop r12
    pop rdi
    pop rsi
    pop rbx

    mov rsp, rbp
    pop rbp
    ret
displayMemoryInfo ENDP

; Procedure pour fermer et rouvrir un programme
handleCloseProgram PROC
    push rbp
    mov rbp, rsp
    sub rsp, 64                ; Space for shadow storage and local variables
    
    ; Save used registers
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    
    ; Display prompt
    lea rcx, closePrompt
    sub rsp, 32
    call printf
    add rsp, 32
    
    ; Read program number
    lea rcx, formatScanf
    lea rdx, choixNum
    sub rsp, 32
    call scanf
    add rsp, 32
    
    ; Validate program number
    mov eax, dword ptr [choixNum]
    cmp eax, 1
    jl invalid_close
    cmp eax, 5
    jg invalid_close
    
    ; Calculate program entry address
    dec eax                     ; Convert to 0-based index
    mov r12d, eax              ; Save index
    imul eax, ENTRY_SIZE
    lea rbx, programmes
    add rbx, rax               ; RBX now points to program entry
    
    ; Check program state
    mov al, byte ptr [rbx + 28]
    cmp al, STATE_ID_FERME
    je program_not_loaded
    
    ; Handle based on program state
    cmp al, STATE_ID_EXECUTION
    je close_running
    cmp al, STATE_ID_SWAPPE
    je close_swapped
    jmp program_not_loaded
    
close_running:
    ; Update RAM usage
    mov edx, dword ptr [rbx + 20]   ; Get program size
    sub ramUsed, rdx                ; Decrease RAM usage
    jmp update_status
    
close_swapped:
    ; No need to update RAM usage for swapped programs
    jmp update_status
    
update_status:
    ; Update program state to "Ferme"
    lea rsi, STATE_FERME            ; Source string
    lea rdi, [rbx + 28]            ; Destination in program entry
    mov ecx, 32                     ; Length to copy (including padding)
    rep movsb
    
    ; Display success message
    lea rcx, closeSuccess
    sub rsp, 32
    call printf
    add rsp, 32
    
    ; Display updated program list
    lea rcx, programmes
    sub rsp, 32
    call afficherProgrammes
    add rsp, 32
    
    mov rax, 1                      ; Return success
    jmp close_exit
    
program_not_loaded:
    lea rcx, errNotLoaded
    sub rsp, 32
    call printf
    add rsp, 32
    xor rax, rax                    ; Return error
    jmp close_exit
    
invalid_close:
    lea rcx, invalidChoice
    sub rsp, 32
    call printf
    add rsp, 32
    xor rax, rax                    ; Return error
    
close_exit:
    ; Restore registers
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    
    mov rsp, rbp
    pop rbp
    ret
handleCloseProgram ENDP

; Procedure pour gérer les demandes d'accès à la mémoire
handleMemoryAccess PROC
    push rbp
    mov rbp, rsp
    sub rsp, 80              ; Augmenter l'espace pour la pile

    ; Obtenir le numéro du programme
    lea rcx, memAccessPrompt
    sub rsp, 32              
    call printf
    add rsp, 32
    
    lea rcx, formatScanf
    lea rdx, programNum
    sub rsp, 32
    call scanf
    add rsp, 32
    
    ; Valider d'abord le numéro du programme
    mov eax, dword ptr [programNum]
    cmp eax, 1
    jl invalid_program
    cmp eax, 5
    jg invalid_program
    
    ; Calculer l'adresse de l'entrée du programme
    dec eax
    imul eax, ENTRY_SIZE
    lea rcx, programmes
    add rcx, rax
    
    ; Vérifier si le programme est en cours d'exécution
    cmp byte ptr [rcx + 28], 'E'
    jne not_running
    
    ; Si le programme est en cours d'exécution, continuer avec la demande d'accès mémoire
    lea rcx, addrPrompt
    sub rsp, 32
    call printf
    add rsp, 32
    
    lea rcx, formatHex
    lea rdx, memRequest
    sub rsp, 32
    call scanf
    add rsp, 32
    
    lea rcx, accessTypePrompt
    sub rsp, 32
    call printf
    add rsp, 32
    
    lea rcx, formatScanf
    lea rdx, accessType
    sub rsp, 32
    call scanf
    add rsp, 32
    
    ; Valider le type d'accès
    mov eax, dword ptr [accessType]
    cmp eax, 1
    jl invalid_access_type
    cmp eax, 2
    jg invalid_access_type
    
    ; Valider l'accès mémoire
    mov rcx, [memRequest]
    mov edx, [accessType]
    sub rsp, 32
    call validateMemoryAccess
    add rsp, 32
    
    test rax, rax
    jz access_denied
    
    ; Accès autorisé
    lea rcx, accessGranted
    mov edx, dword ptr [programNum]
    mov r8, [memRequest]
    lea r9, readStr
    cmp dword ptr [accessType], MEM_WRITE
    jne print_access
    lea r9, writeStr

print_access:
    sub rsp, 32
    call printf
    add rsp, 32
    mov rax, 1              ; Return success
    jmp mem_access_exit
    
access_denied:
    ; Préparer la pile pour printf avec 5 paramètres
    sub rsp, 32              ; Shadow space
    
    lea rcx, accessDenied    ; Format string
    mov edx, dword ptr [programNum]  ; Programme number
    mov r8, [memRequest]     ; Adresse
    lea r9, readStr         ; Type d'accès (lecture par défaut)
    cmp dword ptr [accessType], MEM_WRITE
    jne print_denied
    lea r9, writeStr        ; Si écriture, changer le type
    
    ; Empiler le cinquième paramètre (raison de refus)
    lea rax, errOutOfBounds
    mov [rsp + 32], rax     ; 5ème paramètre à [rsp + 32]
    
print_denied:
    call printf
    add rsp, 32             ; Restaurer la pile
    xor rax, rax           ; Return error
    jmp mem_access_exit
    
invalid_program:
    lea rcx, invalidChoice
    sub rsp, 32
    call printf
    add rsp, 32
    xor rax, rax           ; Return error
    jmp mem_access_exit
    
not_running:
    lea rcx, errNotLoaded
    sub rsp, 32
    call printf
    add rsp, 32
    xor rax, rax           ; Return error
    jmp mem_access_exit
    
invalid_access_type:
    lea rcx, errInvalidAccess
    sub rsp, 32
    call printf
    add rsp, 32
    xor rax, rax           ; Return error
    
mem_access_exit:
    mov rsp, rbp
    pop rbp
    ret
handleMemoryAccess ENDP

; Procedure pour valider l'accès à la mémoire
; Entrée: rcx = adresse à vérifier, edx = type d'accès
; Sortie: rax = 1 si l'accès est autorisé, 0 si refusé
validateMemoryAccess PROC
    push rbp
    mov rbp, rsp
    push rbx
    push rsi
    push rdi
    
    ; Sauvegarder l'adresse originale
    mov rdi, rcx
    
    ; Vérifier si l'adresse est dans la RAM
    cmp rdi, rbx            ; Compare avec le début de la RAM
    jb access_invalid
    
    mov rax, rbx
    add rax, [segmentSizeRAM]
    cmp rdi, rax           ; Compare avec la fin de la RAM
    ja check_virtual_memory
    
    ; Calculer l'offset dans la RAM
    sub rdi, rbx
    cmp rdi, ramUsed       ; Vérifier si dans la zone utilisée
    jae access_invalid
    
    ; Vérifier le type d'accès
    cmp edx, MEM_READ
    je access_valid
    
    cmp edx, MEM_WRITE
    jne access_invalid
    
    ; Autoriser l'écriture pour les données
    mov rax, 1
    jmp validate_exit
    
check_virtual_memory:
    ; Vérifier si l'adresse est dans la mémoire virtuelle
    cmp rdi, rsi           ; Compare avec le début de la MV
    jb access_invalid
    
    mov rax, rsi
    add rax, [segmentSizeMV]
    cmp rdi, rax          ; Compare avec la fin de la MV
    ja access_invalid
    
access_valid:
    mov rax, 1
    jmp validate_exit
    
access_invalid:
    xor rax, rax
    
validate_exit:
    pop rdi
    pop rsi
    pop rbx
    mov rsp, rbp
    pop rbp
    ret
validateMemoryAccess ENDP

; Ajouter cette nouvelle procedure
displayProgramLocations PROC
    push rbp
    mov rbp, rsp
    sub rsp, 64
    
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14        ; Sauvegarder les adresses de base des programmes
    
    ; Afficher l'en-tête
    lea rcx, memLocHeader
    sub rsp, 32
    call printf
    add rsp, 32
    
    ; Initialiser la boucle
    lea r12, programmes    ; Tableau des programmes
    xor r13d, r13d        ; Compteur de programmes (0-4)
    mov r14, 0            ; Offset courant dans RAM/MV
    
loc_loop:
    ; Afficher les informations du programme
    sub rsp, 32
    lea rcx, progLocFmt
    inc r13d              ; Numéro du programme (1-5)
    mov edx, r13d         ; Numéro du programme
    mov r8, r12           ; Nom du programme
    
    ; Déterminer la chaîne de localisation en fonction de l'état
    cmp byte ptr [r12 + 28], 'E'    ; Vérifier si en cours d'exécution
    je prog_in_ram
    cmp byte ptr [r12 + 28], 'S'    ; Vérifier si swappé
    je prog_in_vm
    
    ; Non chargé
    lea r9, notLoadedStr
    xor rax, rax          ; Pas d'adresse à afficher
    jmp print_location
    
prog_in_ram:
    lea r9, inRAMStr
    ; Calculer l'adresse en RAM
    mov rax, rbx          ; Base de la RAM
    add rax, r14          ; Ajouter l'offset courant
    ; Mettre à jour l'offset pour le programme suivant
    mov edx, dword ptr [r12 + 20]
    add r14, rdx
    jmp print_location
    
prog_in_vm:
    lea r9, inVMStr
    ; Calculer l'adresse en MV
    mov rax, rsi          ; Base de la MV
    add rax, r14          ; Ajouter l'offset courant
    ; Mettre à jour l'offset pour le programme suivant
    mov edx, dword ptr [r12 + 20]
    add r14, rdx
    
print_location:
    mov [rsp + 32], rax   ; Stocker l'adresse comme cinquième paramètre
    call printf
    add rsp, 32
    
    ; Passer au programme suivant
    add r12, ENTRY_SIZE
    cmp r13d, 5
    jl loc_loop
    
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    
    mov rsp, rbp
    pop rbp
    ret
displayProgramLocations ENDP

END
