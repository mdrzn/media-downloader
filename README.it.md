# <a href="https://github.com/mdrzn/media-downloader/releases"><img align="right" height="20" src="https://img.shields.io/github/downloads/mdrzn/media-downloader/total?label=download&amp;color=26af92" alt="Download delle release"></a> <a href="README.it.md" title="Italiano"><img align="right" width="22" height="22" src="https://github.githubassets.com/images/icons/emoji/unicode/1f1ee-1f1f9.png?v8" alt="IT"></a><a href="README.md" title="English"><img align="right" width="22" height="22" src="https://github.githubassets.com/images/icons/emoji/unicode/1f1ec-1f1e7.png?v8" alt="EN"></a>&nbsp; Media Downloader per Windows

[![Windows x64](https://img.shields.io/badge/Windows-x64-2870b8)](https://github.com/mdrzn/media-downloader/releases/latest)
[![Licenza](https://img.shields.io/badge/licenza-GPL--3.0--or--later-79889a)](LICENSE)

Scarica video e audio, segui i VOD di Twitch e Kick e genera sottotitoli sul tuo PC. Se vuoi saltare da un argomento all’altro in una diretta di diverse ore, puoi trasformare i sottotitoli in capitoli navigabili.

**[Scarica Media Downloader per Windows x64](https://github.com/mdrzn/media-downloader/releases/latest)** · [Versione precedente per .NET](https://github.com/mdrzn/media-downloader-dotnet)

![Download e coda dei lavori](docs/download-it.png)

In **Impostazioni → Lingua dell’app** scegli **Windows**, **English** o **Italiano**. Con **Windows** l’app segue la lingua di visualizzazione del sistema. Usa l’italiano per tutte le varianti regionali italiane e l’inglese negli altri casi. La scelta vale subito e resta salvata. Puoi trascrivere in una lingua diversa da quella dell’interfaccia.

## Installazione

1. Estrai lo ZIP della release. L’interfaccia è scritta in Blood e usa Win32. L’eseguibile funziona senza .NET.
2. Avvia `Setup.cmd` e scegli i componenti da installare. Se hai già l’edizione .NET con gli strumenti installati, puoi saltare questo passaggio e riutilizzarli in lettura.
3. Apri `MediaDownloaderBlood.exe`. Se Windows segnala che manca VCRUNTIME140.dll, installa il [runtime Visual C++ x64](https://aka.ms/vs/17/release/vc_redist.x64.exe).

| Scelta in Setup | Componenti | Spazio installato indicativo |
| --- | --- | ---: |
| 1 | yt-dlp, FFmpeg e FFprobe | 356 MiB |
| 2 | Download e Cohere Transcribe 2, 2B FP16 | 5,4 GiB |
| 3 | Download e Whisper large-v3-turbo | 3,1 GiB |
| 4 | Download ed entrambi i motori | 8,1 GiB |

Lo ZIP contiene l’app e lo script di installazione. I componenti si scaricano a parte e richiedono spazio aggiuntivo durante l’estrazione. Setup controlla gli hash SHA-256 e installa i file in `%LOCALAPPDATA%\MediaDownloaderBlood\tools`. Puoi rieseguirlo con l’app chiusa per aggiornare yt-dlp o aggiungere un motore. In PowerShell puoi usare `./Setup.ps1 -Mode All` oppure `Basic`, `Cohere`, `Whisper`.

Le build di trascrizione distribuite da Setup sono per GPU NVIDIA con driver compatibili con CUDA 12. Consulta le schede di [Cohere Transcribe 2](https://huggingface.co/CohereLabs/cohere-transcribe-2.0), della [conversione GGUF](https://huggingface.co/handy-computer/cohere-transcribe-2.0-gguf) e di [Whisper](https://huggingface.co/ggerganov/whisper.cpp) per i modelli e le licenze. Usa solo contenuti che hai il diritto di scaricare ed elaborare.

## Prima prova

1. Incolla un link in **Download**, scegli Video o Audio e imposta la qualità. Se vuoi provare soltanto il download, spegni **Sottotitoli** prima di premere **Scarica**.
2. Per un video già sul disco, scegli il motore in basso a sinistra, quindi usa **Trascrivi file** o trascina il video nella finestra. **Cohere su Twitch** riconosce i link Twitch e i nomi che terminano in `[v1234]` prima dell’estensione. **Cohere 2B** usa Cohere per tutti i file. Per i VOD in inglese scegli `en` in Impostazioni.
3. Trovi i risultati in **Cronologia**. Un clic su un lavoro concluso apre la cartella. Il menu con i tre puntini consente di riprovare, consultare i log o rimuovere la voce.
4. **Sospendi la coda** blocca l’avvio di nuovi lavori. I processi già attivi proseguono. Per annullare un singolo lavoro usa la croce sulla sua riga. I frammenti di download e i log possono rimanere nella cartella di lavoro per il tentativo successivo.
5. Con **Chiudi nell’area di notifica** attivo, la X nasconde la finestra. Per uscire usa **Ctrl+Q** o il menu dell’icona verde nell’area di notifica. La coda riparte alla successiva apertura.

## Vista rapida

Passa il mouse sull’icona di Media Downloader nell’area di notifica di Windows per leggere lo stato e l’ora del prossimo controllo. Un clic sinistro apre la finestra principale. Con il destro puoi gestire la coda senza aprirla.

<img src="docs/quick-it.png" width="420" alt="Vista rapida con stato della coda, canali e file recenti">

*Esempio con nomi di file fittizi.*

- Seleziona un file recente per evidenziarlo in Esplora file. La sigla **CC** indica che è stato creato un file di sottotitoli.
- In **Canali** puoi controllare le novità o scaricare l’ultimo VOD concluso. In **Apri cartella** scegli la destinazione che vuoi consultare.
- **Sospendi la coda** impedisce l’avvio di nuovi lavori. Quelli in corso proseguono.
- Usa ↑ e ↓ per spostarti, Invio per scegliere ed Esc per tornare indietro o chiudere. Seleziona **Esci** per chiudere l’app.

## File, canali e impostazioni

Al primo avvio, l’app legge le preferenze compatibili della versione C# e salva una copia in `%APPDATA%\MediaDownloaderBlood`. Coda, cronologia, stato dei canali e cartella di lavoro sono separati. Le cartelle finali dei media possono coincidere. Evita di scaricare contemporaneamente lo stesso contenuto nelle due app.

Il monitoraggio degli appunti, Ctrl+Alt+D, l’uso dei cookie e i controlli automatici dei singoli canali partono disattivati. Se servono cookie, scegli il file in Impostazioni e abilita l’opzione. Il downloader usa una copia temporanea per ciascun lavoro. Nel profilo possono essere salvati indirizzi dei video e percorsi locali. Controlla i log prima di condividerli.

In **Canali**, aggiungi un link Twitch o Kick e attiva il canale. Al primo controllo l’app registra i VOD già presenti. I controlli successivi cercano le novità e rimandano il VOD più recente durante una diretta. Il menu del canale permette di richiedere l’ultimo VOD concluso. Per evitare duplicati lascia attiva l’automazione in una sola versione.

L’app produce un SRT con il codice lingua, ad esempio `video.en.srt`. Se il file esiste, conserva il precedente. Per i file locali con incorporamento abilitato crea una copia `.sub.mp4` o equivalente, senza ricodificare il video. Disattiva l’incorporamento per produrre solo l’SRT e risparmiare spazio. Per un nuovo download con incorporamento la versione finale contiene la traccia di testo. Se il passaggio fallisce, controlla Cronologia.

### Riprendere una trascrizione lunga

Se Cohere raggiunge il limite di output, si ripete o riceve troppo audio, l’app divide il segmento in un punto a basso volume e riprova solo quel tratto. Se il problema persiste, il messaggio indica il minuto e il secondo della registrazione.

Dopo un’interruzione, scegli **Riprova** oppure seleziona di nuovo il video salvato. Mantieni la stessa lingua di Cohere e la stessa cartella di lavoro. La sottocartella `.cohere-resume` contiene le parole e i tempi dei segmenti completati. L’app riutilizza i segmenti con audio identico, ricostruisce l’SRT in ordine e rimuove i punti di ripresa usati dopo aver scritto il file. Se abbandoni un lavoro, puoi eliminare i dati residui a programma chiuso.

## Capitoli per argomento

In **Impostazioni → Capitoli** scegli un servizio, indica il modello e premi **Salva**. Puoi cambiare servizio senza perdere i modelli salvati.

![Scelta del modello in OpenRouter](docs/chapters-it.png)

| Servizio | Come configurarlo |
| --- | --- |
| Claude Code | Installa la CLI nella distribuzione WSL predefinita e accedi. Puoi scegliere un alias come `sonnet` o lasciare il campo vuoto per usare il modello predefinito. |
| Codex | Accedi da WSL e scegli un modello disponibile per il tuo account. Anche qui puoi lasciare vuoto il campo. |
| OpenRouter | Premi **Carica modelli**, digita una parte del nome per filtrare e premi **Scegli modello**. Inserisci una chiave [OpenRouter](https://openrouter.ai/keys). |
| API compatibile | Inserisci l’URL completo di Chat Completions e l’ID del modello. Usa HTTPS o un server locale come `http://127.0.0.1:8080/v1/chat/completions`. La chiave è facoltativa per server che non richiedono autenticazione. |

Per i servizi con chiave serve curl 8.3 o successivo in Windows. Windows conserva la chiave in Gestione credenziali, associata all’indirizzo del servizio. Per sostituirla inserisci la nuova chiave e salva. Per eliminarla usa **Rimuovi**.

Premi **Scegli video** nella pagina Capitoli oppure **Genera capitoli** dal menu di un video in Cronologia. L’app cerca l’SRT accanto al video. Se manca o ci sono più lingue, puoi selezionarlo. Prima di procedere controlla il nome del file e la destinazione nella conferma. La trascrizione audio è locale. La generazione dei capitoli invia al servizio scelto estratti di testo con i tempi e può consumare credito. Il catalogo OpenRouter si carica su richiesta.

Il risultato è una copia come `video.chapters.mp4` nella stessa cartella, con i capitoli incorporati e senza ricodifica del video. Serve spazio per la copia. L’app conserva l’originale e rifiuta di sovrascrivere una copia già presente. I titoli prodotti dal modello possono contenere errori.

## Scorciatoie

| Tasti | Azione |
| --- | --- |
| Ctrl+V | Incolla un link |
| Ctrl+L | Seleziona il campo del link |
| Ctrl+O | Scegli un file da trascrivere |
| Ctrl+1 / 2 / 3 / 4 / 5 | Download, Cronologia, Canali, Impostazioni, Capitoli |
| Ctrl+, | Impostazioni |
| Ctrl+Alt+D | Mostra l’app e incolla dagli appunti, se abilitato |
| Ctrl+Q | Esci |

Per avviare l’app nell’area di notifica, aggiungi `--tray` alla destinazione del collegamento di avvio. Se l’icona non è disponibile, l’app mostra la finestra.

Da PowerShell, questi comandi raggiungono anche la finestra già aperta.

```powershell
.\MediaDownloaderBlood.exe --tray
.\MediaDownloaderBlood.exe --settings
.\MediaDownloaderBlood.exe --download "https://example.org/clip.mp4"
.\MediaDownloaderBlood.exe --audio "https://example.org/clip.mp4"
.\MediaDownloaderBlood.exe --transcribe "E:\Video\clip.mp4"
.\MediaDownloaderBlood.exe --pause
.\MediaDownloaderBlood.exe --resume
.\MediaDownloaderBlood.exe --check
.\MediaDownloaderBlood.exe --latest nomeCanale
.\MediaDownloaderBlood.exe --quit
```

## Compilazione e verifiche

Servono Blood 0.0.24 per Windows x64 e una toolchain di collegamento Windows compatibile. Lo script compila da una copia temporanea per poter conservare il progetto anche su un volume diverso da quello di sistema. Per compilare mentre l’app è aperta, aggiungi `-OutputDirectory .\dist` al comando di build e usa l’eseguibile nella cartella scelta.

```powershell
.\tools\build.ps1 -Test
.\MediaDownloaderBlood.exe --diagnose | Out-String
python tests\smoke.py
python tests\chapters.py
python tests\recovery.py
python tests\gpu.py "E:\Video\clip.mp4" --mode cohere --seconds 90
```

Il test `recovery.py` richiede anche Clang e LLD di LLVM per Windows. Usa un modello simulato in una cartella temporanea per verificare i tentativi e la ripresa senza GPU.

Python serve solo ai test d’integrazione. Il test locale serve un video sintetico su loopback. Il test GPU estrae una clip temporanea, verifica i tempi dell’SRT, la lingua della traccia incorporata e l’integrità del file della prova. Per eseguire il test usa parlato inglese. I modi supportati sono `cohere`, `whisper` e `download`.

## Licenza

GPL-3.0-or-later, come Media Downloader. Le componenti di disegno e gestione della finestra derivate da Doppler sono accompagnate dalla licenza MIT in LICENSE-Doppler.txt. Le licenze del runtime Blood sono incluse nella cartella del progetto.
