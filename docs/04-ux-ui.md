# UX and UI

How people move through the app, and every screen in every state. Part of the [master plan](00-master-plan.md). Colours and components are in the [design system](05-brand-design-system.md).

**Try it:** download the repository and open `design/screens/index.html` in a browser. Tap through it like the app, or pick any screen from the list.

The Ethiopic text in the screens is the alphabet in order. It is a placeholder, not Harari.

## Contents

1. [People and journeys](#people-and-journeys)
2. [App map](#app-map)
3. [Main flows](#main-flows)
4. [Rules](#rules)
5. [Every screen and its states](#every-screen-and-its-states)
6. [Usability test script](#usability-test-script)

## People and journeys

These people are invented from the audiences in the plan. Interviews must confirm or replace them.

| | Diaspora parent | International visitor | Amharic speaker | Afaan Oromo speaker |
|---|---|---|---|---|
| Situation | Understands Harari, cannot read it, has two children | Visits Harar in three months | Works in Harar | Trades at the market |
| Wants | Read to the children, say things correctly | Greet, buy, be polite | Speak with neighbours | Bargain and chat |
| Worry | “I will make mistakes in front of family” | “Where do I start?” | “I already know the letters” | “Everything is explained in Amharic” |
| First week | Family words, slow audio | Unit 1, saves ten phrases | Skips script, starts Unit 1 | Afaan Oromo menus, Unit 3 |
| Best moment | A grandparent understands the recording | First real greeting | A neighbour answers in Harari | A full bargain in Harari |

## App map

```mermaid
flowchart TB
  F[First run] --> L[Learn]
  L --> M[Journey map] --> U[Unit] --> S[Lesson] --> E[Lesson complete] --> L
  D[Dictionary] --> Q[Search] --> W[Word entry]
  D --> A[Alphabet] --> T[Letter]
  W --> G[Sentence lens] --> V[Verb table]
  P[Practice] --> R[Review]
  P --> B[My Words]
  C[Culture] --> K[Culture card] --> W
  C --> H[Scene] --> W
  I[Me] --> O[Downloads]
  I --> X[Settings]
```

Five tabs are always in the same place: **Learn, Dictionary, Practice, Culture, Me**. Tabs hide during a lesson or a review. Search is one tap from Home and is the first thing on Dictionary.

## Main flows

| Flow | Steps | Aim |
|---|---|---|
| First run | Welcome → language → reason → script and goal → Home | Under a minute, no account |
| Look up a word | Dictionary → type → tap → hear | Sound in 3 taps after opening the app |
| Take a lesson | Home → Continue → about 10 steps → summary | 5 to 7 minutes |
| Review | Home or Practice → remember → show → rate | About 3 minutes for 12 words |
| Save a word | Word entry → bookmark | 1 tap; undo is offered |
| Go offline | Me → Downloads → choose a unit | The size is shown first |
| Change language | Me → Settings → Explain in | Takes effect at once, progress is kept |

```mermaid
flowchart LR
  A[Type in any language] --> B{Match?}
  B -->|Yes| C[Results] --> D[Entry] --> E[Hear, save, share]
  B -->|Close| F[Did you mean?] --> C
  B -->|No| G[Suggest a missing word]
```

## Rules

### Three scripts on one screen

- Harari is always the largest text. Order: Ethiopic, Latin, then Arabic if turned on.
- Arabic sits on the right and runs right to left. The rest of the screen does not flip.
- Mark every text with its language, so a screen reader uses the right voice.
- Every text field says what it is for, also when something is typed in it, and also before Android 9.
- What can be tapped is called a button, and no number is read without its meaning.
- Never cut a word with “…”. Make the box taller.

### Longer text

Amharic and Afaan Oromo can be longer than English. Buttons grow to two lines. Test every screen with text 40% longer.

### One hand

Main buttons are at the bottom. Back and close are at the top left, and swiping back also works. Nothing needs two fingers.

### Accessibility

- WCAG AA contrast in both themes. See the [contrast table](../design/contrast.md).
- Touch targets of at least 44px.
- Text up to 200% without losing content.
- Every icon button has a name that is read aloud.
- Colour never stands alone: answers also have an icon and words.
- Reduced motion turns animation off, and pages appear at once.
- Listening exercises can be switched off, and so can speaking. “I can’t listen now” does it for one lesson.
- Someone who uses a screen reader can skip tracing a letter.

### Words in the app

| Do | Do not |
|---|---|
| “Not yet. This word means water.” | “Wrong!” |
| “12 words to review” | “You are falling behind” |
| “You are offline. Downloaded units still work.” | “Error 503” |
| “Download again” | “OK” |

Use short sentences, everyday words and “you”. Say what happened, then what to do. Buttons say what they do. The text must be easy to translate: no idioms or jokes that depend on English.

## Every screen and its states

“–” means the state cannot happen there.

### First run

| Splash | Welcome | Base language | Goal and reason |
|---|---|---|---|
| <img src="assets/screens/01-splash.png" width="195" alt="Splash"> | <img src="assets/screens/02-welcome.png" width="195" alt="Welcome"> | <img src="assets/screens/03-language.png" width="195" alt="Base language"> | <img src="assets/screens/04-goal.png" width="195" alt="Goal and reason"> |

| Script comfort and daily goal |
|---|
| <img src="assets/screens/05-comfort.png" width="195" alt="Script comfort and daily goal"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Splash | Shows the mark while the app opens | – | This is the loading state. If it passes 2 seconds, add “Getting ready” | If data is damaged, open Error | Same | Leads to Welcome |
| Welcome | Says what the app does in one sentence | – | – | – | Same | Shown once. “Look up a word first” skips the setup |
| Base language | Chooses English, Amharic or Afaan Oromo | – | – | – | Same; all three are built in | The phone’s language is chosen already |
| Goal and reason | Picks first words by reason | – | – | – | Same | Nothing is chosen; Skip is allowed |
| Script comfort and daily goal | Sets script help and minutes a day | – | – | – | Same | “Not yet” and 5 minutes are chosen |

### Learn

| Home | Jugol Journey map | Unit detail |
|---|---|---|
| <img src="assets/screens/06-home.png" width="195" alt="Home"> | <img src="assets/screens/07-map.png" width="195" alt="Jugol Journey map"> | <img src="assets/screens/08-unit.png" width="195" alt="Unit detail"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Home | One clear next step, reviews, word of the day | No reviews: “Nothing to review today” | Grey blocks keep the layout | Card with “Try again”; the rest still works | Same; undownloaded lessons show an icon | “Start lesson 1”, no streak shown |
| Jugol Journey map | Shows the way through the city | – | Path first, then places | Card with “Try again” | Undownloaded units show a download icon | First place pulses once |
| Unit detail | Lists lessons in a unit | – | Grey rows | Card with “Try again” | Offers download later | First lesson is open |

### Lesson

| Listen and pick | Match pairs | Build the sentence | Type what you hear |
|---|---|---|---|
| <img src="assets/screens/09-pick.png" width="195" alt="Listen and pick"> | <img src="assets/screens/10-match.png" width="195" alt="Match pairs"> | <img src="assets/screens/11-build.png" width="195" alt="Build the sentence"> | <img src="assets/screens/12-type.png" width="195" alt="Type what you hear"> |

| Trace the letter | Speak and compare | Dialogue role-play | Feedback: correct |
|---|---|---|---|
| <img src="assets/screens/13-trace.png" width="195" alt="Trace the letter"> | <img src="assets/screens/14-speak.png" width="195" alt="Speak and compare"> | <img src="assets/screens/15-dialogue.png" width="195" alt="Dialogue role-play"> | <img src="assets/screens/16-correct.png" width="195" alt="Feedback: correct"> |

| Feedback: not yet | Lesson complete |
|---|---|
| <img src="assets/screens/17-wrong.png" width="195" alt="Feedback: not yet"> | <img src="assets/screens/18-done.png" width="195" alt="Lesson complete"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Listen and pick | Hear, then choose | – | Audio is loaded before the lesson starts | Sound fails: show the word, do not count it | Works from the pack | One-line hint |
| Match pairs | Join word and meaning | – | As above | – | Works from the pack | Hint on the first pair |
| Build the sentence | Put words in order | Empty line shows where words go | As above | – | Works from the pack | Hint: tap a word |
| Type what you hear | Write what you hear | Check is off until something is typed | As above | Sound fails: skip, not counted | Works from the pack | Explains that both scripts work |
| Trace the letter | Draw a letter | Done is off until a line is drawn | – | – | Works from the pack | First stroke plays once |
| Speak and compare | Record and compare | No recording: only the native voice | – | No microphone permission: explain and offer to skip | Works; stays on the phone | Asks for the microphone here, not earlier |
| Dialogue role-play | Answer in a conversation | – | As above | No microphone: tap an answer | Works from the pack | Says who you are talking to |
| Feedback: correct | Confirms and moves on | – | – | – | Same | – |
| Feedback: not yet | Shows the right answer kindly | – | – | – | Same | Says “This word comes back later” |
| Lesson complete | Shows what was gained | – | – | Progress is saved before this opens | Same | Explains the basket |

### Dictionary

| Dictionary home | Search results | Word entry | Sentence with grammar lens |
|---|---|---|---|
| <img src="assets/screens/19-dictionary.png" width="195" alt="Dictionary home"> | <img src="assets/screens/20-search.png" width="195" alt="Search results"> | <img src="assets/screens/21-entry.png" width="195" alt="Word entry"> | <img src="assets/screens/22-grammar.png" width="195" alt="Sentence with grammar lens"> |

| Conjugation table | Alphabet chart | Letter detail |
|---|---|---|
| <img src="assets/screens/23-conjugation.png" width="195" alt="Conjugation table"> | <img src="assets/screens/24-alphabet.png" width="195" alt="Alphabet chart"> | <img src="assets/screens/25-letter.png" width="195" alt="Letter detail"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Dictionary home | Starts a search or a browse | No recent words: show topics only | Grey rows | Card with “Try again” | Same | Hint: “Try your own language” |
| Search results | Finds in any language or script | See Empty: no results | Results replace each other without a flash | Card with “Try again” | Same; missing audio shows an icon | – |
| Word entry | Everything about one word | Missing parts are left out, never shown empty | Text first, sound after | “This word was removed” with a way back | Text works; sound offers a download | Hint: tap a word in the example |
| Sentence with grammar lens | Explains each word in a sentence | No analysis yet: meaning only | – | – | Same | Hint: tap a word |
| Conjugation table | All forms of a verb | Missing forms show “Not added yet” | Grey rows | – | Same | – |
| Alphabet chart | All letters, and which are learned | – | – | – | Same | No letter is coloured |
| Letter detail | One letter: sound, forms, word | No example yet: hide that part | – | – | Sound offers a download | – |

### Practice

| Practice hub | Review card | My Words basket |
|---|---|---|
| <img src="assets/screens/26-practice.png" width="195" alt="Practice hub"> | <img src="assets/screens/27-review.png" width="195" alt="Review card"> | <img src="assets/screens/28-words.png" width="195" alt="My Words basket"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Practice hub | Picks a kind of practice | “All done for today” and a free practice | Grey rows | Card with “Try again” | Same | “Finish one lesson first” |
| Review card | Remember, then rate | See Practice hub | – | Rating is saved at once; nothing is lost | Same | Explains the four buttons. The meaning is hidden until tapped |
| My Words basket | The personal word list | “Words you learn or save appear here” | Grey rows | Card with “Try again” | Same | Empty basket |

### Culture

| Culture hub | Culture card | Scene explorer |
|---|---|---|
| <img src="assets/screens/29-culture.png" width="195" alt="Culture hub"> | <img src="assets/screens/30-card.png" width="195" alt="Culture card"> | <img src="assets/screens/31-scene.png" width="195" alt="Scene explorer"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Culture hub | Stories and places | Only approved cards are listed | Grey pictures | Card with “Try again” | Undownloaded cards show an icon | – |
| Culture card | One short, sourced story | – | Text first, picture after | – | Text works; picture offers a download | – |
| Scene explorer | Tap objects to hear them | – | Picture, then points | Picture fails: show a word list | Needs the culture pack | First point pulses once |

### Me

| Profile and progress | Achievements | Settings | Offline downloads |
|---|---|---|---|
| <img src="assets/screens/32-me.png" width="195" alt="Profile and progress"> | <img src="assets/screens/33-achievements.png" width="195" alt="Achievements"> | <img src="assets/screens/34-settings.png" width="195" alt="Settings"> | <img src="assets/screens/35-offline.png" width="195" alt="Offline downloads"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Profile and progress | Shows learning over time | No bars: “Your first week starts today” | Grey blocks | Card with “Try again” | Same | Guest note is shown |
| Achievements | Finished and growing baskets | All baskets start empty | – | – | Same | – |
| Settings | Changes anything chosen before | – | – | A failed change goes back and says so | Same | – |
| Offline downloads | Adds and removes packs | “Nothing downloaded except the basics” | Weave bar and size | “Not enough space” with the size needed | Downloads wait and continue later | Suggests Unit 1 to 3 |

### System

| Empty: no results | Offline | Error | Share card |
|---|---|---|---|
| <img src="assets/screens/36-noresults.png" width="195" alt="Empty: no results"> | <img src="assets/screens/37-nonet.png" width="195" alt="Offline"> | <img src="assets/screens/38-error.png" width="195" alt="Error"> | <img src="assets/screens/39-share.png" width="195" alt="Share card"> |

| Word-of-the-day widget | App icon options |
|---|---|
| <img src="assets/screens/40-widget.png" width="195" alt="Word-of-the-day widget"> | <img src="assets/screens/41-icons.png" width="195" alt="App icon options"> |

| Screen | Purpose | Empty | Loading | Error | Offline | First time |
|---|---|---|---|---|---|---|
| Empty: no results | Helps when nothing matches | This is the empty state | – | – | Suggestions are saved and sent later | – |
| Offline | Explains what still works | – | “Try again” shows progress | – | This is the offline state | – |
| Error | Says what broke and how to fix it | – | “Download again” shows progress | This is the error state | Offers another downloaded lesson | – |
| Share card | Makes a picture of a word | – | Picture is made in under a second | “Could not save. Allow access to photos” | Same | – |
| Word-of-the-day widget | A word on the home screen | “Open the app to choose words” | – | Shows the last good word | Same | – |
| App icon options | Changes the app icon | – | – | Goes back to teal | Same | – |

### Dark theme

| Home | Word entry | Lesson | Journey | Review |
|---|---|---|---|---|
| <img src="assets/screens/06-home-dark.png" width="160" alt="Home, dark theme"> | <img src="assets/screens/21-entry-dark.png" width="160" alt="Word entry, dark theme"> | <img src="assets/screens/09-pick-dark.png" width="160" alt="Lesson, dark theme"> | <img src="assets/screens/07-map-dark.png" width="160" alt="Journey, dark theme"> | <img src="assets/screens/27-review-dark.png" width="160" alt="Review, dark theme"> |

## Usability test script

**Who:** five people from each main audience. **How long:** 30 minutes. **What:** the app on their own phone. How to install it, what to ask and what to write down: [Try the app](try-the-app.md).

**Start.** “We are testing the app, not you. Please think aloud. The Harari is not real yet, and there are no recordings.” Ask for permission before recording.

| # | Task | Success |
|---|---|---|
| 1 | Get to your first lesson | Reaches the lesson without help |
| 2 | Finish the lesson | Reaches “Lesson complete” |
| 3 | Find out how to say *water* | Finds the entry |
| 4 | Record yourself and listen | Finds “Say it, then compare” and hears their voice |
| 5 | Send a friend a picture of a word | Opens the share menu |
| 6 | Say what the basket tells you | Connects it with remembered words |
| 7 | Review; explain the four buttons | Explains them roughly |
| 8 | Change the explanations to another language | Finds Settings |
| 9 | Get a reminder every evening | Turns it on |
| 10 | Report a wrong meaning | Reaches the report page or the share menu |

When there are recordings, add: “Hear it, and hear it more slowly.” When there are downloads, add: “You are about to fly. Get Unit 3 ready.”
