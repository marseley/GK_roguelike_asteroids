/**
 * Tworzy ankietę playtestową w Google Forms.
 * Użycie: script.google.com -> Nowy projekt -> wklej -> wybierz createPlaytestForm -> Uruchom.
 * Linki do formularza pojawią się w "Dzienniku wykonania".
 */
function createPlaytestForm() {
  const form = FormApp.create('Playtest – Roguelike Asteroids');
  form.setDescription(
    'Dzięki za zagranie! Ankieta zajmie ok. 3 minuty. ' +
    'Wypełnij ją po 2–3 podejściach do gry.'
  );
  form.setProgressBar(true);

  const enemies = [
    'Asteroidy',
    'UFO (spodek)',
    'Zielone myśliwce (lecą trójką)',
    'Czerwony rój (krąży w kole)'
  ];
  const upgrades = [
    'Prędkość statku', 'Manewrowość', 'Rozmiar statku', 'Tarcza',
    'Szybkostrzelność', 'Rozmiar pocisków', 'Prędkość pocisków',
    'Wielostrzał', 'Przelicznik XP'
  ];
  const wholeNumber = FormApp.createTextValidation()
    .setHelpText('Wpisz liczbę')
    .requireWholeNumber()
    .build();

  // --- O tobie ---
  form.addMultipleChoiceItem()
    .setTitle('Jak często grasz w gry?')
    .setChoiceValues(['Prawie wcale', 'Okazjonalnie', 'Regularnie', 'Bardzo dużo'])
    .setRequired(true);

  form.addTextItem()
    .setTitle('Do której fali doszedłeś/aś w każdym podejściu?')
    .setHelpText('Przepisz z ekranu końca gry ("Wszystkie podejścia"), np. 2, 4, 3')
    .setRequired(true);

  form.addTextItem()
    .setTitle('Link do screenshota ekranu końca gry (opcjonalnie)')
    .setHelpText('Np. Imgur albo Dysk Google z dostępem przez link');

  // --- Trudność ---
  form.addPageBreakItem().setTitle('Poziom trudności');

  form.addGridItem()
    .setTitle('Jak trudny był każdy przeciwnik?')
    .setRows(enemies)
    .setColumns(['1 – za łatwy', '2', '3 – w sam raz', '4', '5 – za trudny'])
    .setRequired(true);

  form.addMultipleChoiceItem()
    .setTitle('Co najczęściej cię zabijało?')
    .setChoiceValues(enemies.concat(['Pociski UFO']))
    .showOtherOption(true)
    .setRequired(true);

  form.addTextItem()
    .setTitle('W której fali gra zrobiła się wyraźnie trudna?')
    .setValidation(wholeNumber);

  form.addParagraphTextItem()
    .setTitle('Komentarz do przeciwników (kto był frustrujący, kto fajny i dlaczego?)');

  // --- Umiejętności ---
  form.addPageBreakItem().setTitle('Umiejętności (ulepszenia)');

  form.addGridItem()
    .setTitle('Jak przydatne było każde ulepszenie?')
    .setHelpText('Jeśli jakiegoś nie wybrałeś/aś, zaznacz to, co o nim myślisz z opisu.')
    .setRows(upgrades)
    .setColumns(['1 – bezużyteczne', '2', '3', '4', '5 – bardzo przydatne'])
    .setRequired(true);

  form.addCheckboxItem()
    .setTitle('Twoje ulubione ulepszenia (maks. 3)')
    .setChoiceValues(upgrades)
    .setValidation(FormApp.createCheckboxValidation().requireSelectAtMost(3).build())
    .setRequired(true);

  form.addParagraphTextItem()
    .setTitle('Czy znalazłeś/aś kombinację ulepszeń, która świetnie ze sobą działała? Jaką?');

  // --- Ogólne wrażenia ---
  form.addPageBreakItem().setTitle('Ogólne wrażenia');

  form.addScaleItem()
    .setTitle('Ogólna trudność gry')
    .setBounds(1, 5)
    .setLabels('Za łatwa', 'Za trudna')
    .setRequired(true);

  form.addScaleItem()
    .setTitle('Sterowanie i ruch statku')
    .setBounds(1, 5)
    .setLabels('Toporne', 'Świetne')
    .setRequired(true);

  form.addScaleItem()
    .setTitle('Tempo zdobywania ulepszeń')
    .setBounds(1, 5)
    .setLabels('Za wolno', 'Za szybko')
    .setRequired(true);

  form.addParagraphTextItem()
    .setTitle('Jedna rzecz, którą byś zmienił/a + ewentualne bugi');

  Logger.log('Link do edycji: ' + form.getEditUrl());
  Logger.log('Link dla graczy: ' + form.getPublishedUrl());
}
