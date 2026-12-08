%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% CST 381 - Artificial Intelligence
%%% GADEA-VILLANOVA Come
%%% Project
%%% Source : https://github.com/coco2n/ALIA-Project-4303.git
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% A Prolog Implementation of connect 4 with IA players
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- set_prolog_flag(color_term, true).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     USEFUL PREDICATES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% Lit une ligne complète sans point final et la convertit en nombre ou en atome
read_input(Val) :-
    read_line_to_string(user_input, Str),
    normalize_space(string(CleanStr), Str),
    (   number_string(Val, CleanStr)
    ->  true
    ;   atom_string(Val, CleanStr)
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     FACTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
:- dynamic player/2.
:- dynamic board/1.

changePlayer(x, o).
changePlayer(o, x).

%.......................................
% display
%.......................................

printCell(x) :- write('\e[91mX\e[0m'), !.
printCell(o) :- write('\e[93mO\e[0m'), !.
printCell(C) :- write(C).

displayLine(1,[[H1|_],[H2|_],[H3|_],[H4|_],[H5|_],[H6|_],[H7|_]]) :-
    printCell(H1), write(' | '),
    printCell(H2), write(' | '),
    printCell(H3), write(' | '),
    printCell(H4), write(' | '),
    printCell(H5), write(' | '),
    printCell(H6), write(' | '),
    printCell(H7), nl
    .

displayLine(X,[[_|T1],[_|T2],[_|T3],[_|T4],[_|T5],[_|T6],[_|T7]]) :-
    X > 1,
    NextX is X - 1,
    displayLine(NextX,[T1,T2,T3,T4,T5,T6,T7])
    .

displayBoard :-
    board([C1,C2,C3,C4,C5,C6,C7]),
    writeln('Current Board:'),
    displayLine(6,[C1,C2,C3,C4,C5,C6,C7]),
    displayLine(5,[C1,C2,C3,C4,C5,C6,C7]),
    displayLine(4,[C1,C2,C3,C4,C5,C6,C7]),
    displayLine(3,[C1,C2,C3,C4,C5,C6,C7]),
    displayLine(2,[C1,C2,C3,C4,C5,C6,C7]),
    displayLine(1,[C1,C2,C3,C4,C5,C6,C7])
    .

%.......................................
% column
%.......................................
% The mark in a column(N) corresponds to an item in a list, as follows:
column([M,_,_,_,_,_],1,M).
column([_,M,_,_,_,_],2,M).
column([_,_,M,_,_,_],3,M).
column([_,_,_,M,_,_],4,M).
column([_,_,_,_,M,_],5,M).
column([_,_,_,_,_,M],6,M).


%.......................................
% move
%.......................................

playMoveInColumn(['?'|T],[Player|T],Player).
playMoveInColumn([H|T1], [H|T2],Player) :-
    H \= '?',
    playMoveInColumn(T1, T2, Player)
    .

playMove([C|T], 1, [NewC|T], Player):-
    playMoveInColumn(C,NewC, Player)
    .

playMove([C|T], N, [C|NewT], Player):-
    N > 1,
    N < 8,
    NextN is N - 1,
    playMove(T, NextN, NewT, Player)
    .

applyIt(_Board, NewBoard) :-
    retractall(board(_)),
    assert(board(NewBoard))
    .

validMoveInColumn(['?'|_]).
validMoveInColumn([H|T]) :-
    H \= '?',
     validMoveInColumn(T)
    .

validMove([C|_], 1) :-
    validMoveInColumn(C)
    .
validMove([_|T], Move) :-
    Move > 1,
    Move < 8,
    NextMove is Move - 1,
    validMove(T, NextMove)
    .

%.......................................
% game_over
%.......................................

gameOver(Board) :-
    \+ validMove(Board, 1),
    \+ validMove(Board, 2),
    \+ validMove(Board, 3),
    \+ validMove(Board, 4),
    \+ validMove(Board, 5),
    \+ validMove(Board, 6),
    \+ validMove(Board, 7)
    .

hauteur(Colonne, H) :-
    include(\==('?'), Colonne, Pions),
    length(Pions, H)
    .

getMark(Board, Col, Line, Mark) :-
    nth1(Col, Board, ListAtCol),
    nth1(Line, ListAtCol, Mark)
    .
direction(1, 0).
direction(0, 1).
direction(1, 1).
direction(1, -1).

gagne(B, IdCol, M) :-
    nth1(IdCol, B, Col),
    hauteur(Col, IdHau),
    IdHau > 0,
    getMark(B, IdCol, IdHau, M),
    gagne2(B, M, IdCol, IdHau), !.

gagne2(B, M, IdCol, IdHau) :-
    direction(DC, DH),
    count(B, M, IdCol, IdHau, DC, DH, N1),
    DC2 is -DC,
    DH2 is -DH,
    count(B, M, IdCol, IdHau, DC2, DH2, N2),
    Total is N1 + N2,
    Total >= 3.

count(B, M, IdCol, IdHau, DC, DH, N) :-
    Col2 is IdCol + DC,
    H2 is IdHau + DH,
    getMark(B, Col2, H2, M), !,
    count(B, M, Col2, H2, DC, DH, N1),
    N is N1 + 1.

count(_, _, _, _, _, _, 0).



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     IA MODULE FOR CONNECT 4
%%% put every AI model here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- useful predicat for IA models ---

gagneningMove(Board, Move, Player) :-
    between(1, 7, Move),
    validMove(Board, Move),
    playMove(Board, Move, NewBoard, Player),
    gagne(NewBoard, Move, Player)
    .

% ---

% --- IA MODELS ---

randomIA(Board, Move, _Player) :-
    repeat,
    random_between(1, 7, Move),
    validMove(Board, Move)
    .


wAndB(Board, Move, Player) :-
    (   gagneningMove(Board, Move, Player)
    ->  true
    ;   changePlayer(Player, OtherPlayer),
        (   gagneningMove(Board, Move, OtherPlayer)
        ->  true
        ;   randomIA(Board, Move, Player),
            true
        )
    )
    .
% --- MonteCarlo ---
monteCarloIA(Board, BestMove, Player) :-
    validMoves(Board, Moves),
    SimulationsPerMove = 200,
    evaluateMovesMC(Board, Moves, Player, SimulationsPerMove, ScoredMoves),
    max_member(_BestScore-BestMove, ScoredMoves), !.

evaluateMovesMC(_, [], _, _, []).
evaluateMovesMC(Board, [Move | Rest], Player, SimulationsPerMove, [Score-Move | RestScored]) :-
    playMove(Board, Move, NextBoard, Player),
    changePlayer(Player, NextPlayer),
    runSimulations(NextBoard, SimulationsPerMove, NextPlayer, Player, 0, Score),
    evaluateMovesMC(Board, Rest, Player, SimulationsPerMove, RestScored).

runSimulations(_, 0, _, _, Acc, Acc) :- !.
runSimulations(Board, N, CurrentPlayer, RootPlayer, Acc, TotalScore) :-
    N > 0,
    simulateRandomGame(Board, CurrentPlayer, RootPlayer, Result),
    NewAcc is Acc + Result,
    N1 is N - 1,
    runSimulations(Board, N1, CurrentPlayer, RootPlayer, NewAcc, TotalScore).

simulateRandomGame(Board, CurrentPlayer, RootPlayer, Result) :-
    (   gameOver(Board)
    ->  Result = 0.5
    ;   wAndB(Board, Move, CurrentPlayer),
        playMove(Board, Move, NextBoard, CurrentPlayer),
        (   gagne(NextBoard, Move, CurrentPlayer)
        ->  (CurrentPlayer == RootPlayer -> Result = 1 ; Result = 0)
        ;   changePlayer(CurrentPlayer, NextPlayer),
            simulateRandomGame(NextBoard, NextPlayer, RootPlayer, Result)
        )
    ).

% --- Minimax ---
%looking every possible move and evaluating the best of them

validMoves(Board, Moves) :-
    findall(Move, (between(1, 7, Move), validMove(Board, Move)), Moves).
    %Fonctionnement : findall/3 exécute la requête Goal de manière exhaustive en déclenchant automatiquement le backtracking sur toutes les branches possibles. À chaque fois que Goal réussit, Prolog copie la valeur instanciée de Template dans une liste interne, puis revient en arrière pour chercher la solution suivante. Une fois toutes les solutions épuisées, il unifie l'ensemble des valeurs collectées avec List (qui vaut [] si aucune solution n'a été trouvée).
    %+Template (entrée) : Le motif ou la variable (ex. Move, ou un terme composé comme Move-Score) dont on souhaite extraire et enregistrer la valeur à chaque succès de Goal.
    %:Goal (entrée) : La requête ou conjonction de prédicats Prolog à évaluer (ex. (between(1, 7, Move), validMove(Board, Move))).
    %-List (sortie) : La liste finale rassemblant toutes les instances de Template produites par les succès successifs de Goal, dans leur ordre de découverte.




% minmaxIA(+Board, -BestMove, +Player)
% Point d'entrée appelé par ia/3.
% Lance MinMax avec une profondeur de recherche fixée (ex. MaxDepth = 4).
minmaxIA(Board, BestMove, Player) :-
    MaxDepth = 4,
    minimax(MaxDepth, Board, Player, Player, Move, _BestScore),
    (   Move > 0
    ->  BestMove = Move
    ;   validMoves(Board, [BestMove | _])
    ), !.

alphaBetaIA(Board, BestMove, Player) :-
    MaxDepth = 7,
    alphaBeta(MaxDepth, Board, Player, Player, Move, _BestScore, -inf, inf),
    (   Move > 0
    ->  BestMove = Move
    ;   validMoves(Board, [BestMove | _])
    ), !.

% minimax(+Depth, +Board, +MaxPlayer, +CurrentPlayer, -BestMove, -BestScore)
% Cœur récursif de l'algorithme MinMax :
% - S'arrête et évalue le plateau si Depth =:= 0 ou si la partie est finie (victoire / plateau plein).
% - Sinon, génère les coups possibles et appelle best/7 pour explorer l'arbre.

% 1. Cas d'arrêt : profondeur atteinte, victoire déjà acquise ou match nul
minimax(Depth, Board, MaxPlayer, _CurrentPlayer, 0, Score) :-
    (   Depth =:= 0
    ;   hasWon(Board, x)
    ;   hasWon(Board, o)
    ;   gameOver(Board)
    ),
    evaluate(Board, MaxPlayer, Score), !.

% 2. Cas récursif : exploration des coups valides au niveau courant
minimax(Depth, Board, MaxPlayer, CurrentPlayer, BestMove, BestScore) :-
    Depth > 0,
    validMoves(Board, AvailableMoves),
    AvailableMoves \= [],
    best(Depth, Board, MaxPlayer, CurrentPlayer, AvailableMoves, BestMove, BestScore), !.

hasWon(Board, Player) :-
    between(1, 7, ColIndex),
    gagne(Board, ColIndex, Player), !.
% best(+Depth, +Board, +MaxPlayer, +CurrentPlayer, +AvailableMoves, -BestMove, -BestScore)
% Parcourt la liste des colonnes jouables AvailableMoves pour CurrentPlayer,
% simule chaque coup, appelle minimax au niveau suivant et retient le meilleur coup via better/8.

% 1. Cas de base : il ne reste qu'un seul coup candidat dans la liste
best(Depth, Board, MaxPlayer, CurrentPlayer, [SingleMove], SingleMove, MoveScore) :-
    playMove(Board, SingleMove, NextBoard, CurrentPlayer),
    changePlayer(CurrentPlayer, NextPlayer),
    NextDepth is Depth - 1,
    minimax(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, MoveScore), !.

% 2. Cas récursif : plusieurs coups candidats dans la liste [FirstMove | RemainingMoves]
best(Depth, Board, MaxPlayer, CurrentPlayer, [FirstMove | RemainingMoves], BestMove, BestScore) :-
    playMove(Board, FirstMove, NextBoard, CurrentPlayer),
    changePlayer(CurrentPlayer, NextPlayer),
    NextDepth is Depth - 1,
    minimax(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, FirstScore),
    best(Depth, Board, MaxPlayer, CurrentPlayer, RemainingMoves, BestRemainingMove, BestRemainingScore),
    better(MaxPlayer, CurrentPlayer, FirstMove, FirstScore, BestRemainingMove, BestRemainingScore, BestMove, BestScore), !.


% better(+MaxPlayer, +CurrentPlayer, +Move1, +Score1, +Move2, +Score2, -BestMove, -BestScore)
% Compare deux coups candidats (Move1/Score1 et Move2/Score2) selon le joueur actif :
% - Si CurrentPlayer == MaxPlayer (noeud MAX) : on garde le score le plus élevé.
% - Si CurrentPlayer \== MaxPlayer (noeud MIN) : on garde le score le plus faible.
% - En cas d'égalité de score : on départage aléatoirement (50/50) pour éviter un jeu déterministe.

% 1. Tour de MAX : Move1 est strictement meilleur que Move2
better(MaxPlayer, MaxPlayer, Move1, Score1, _Move2, Score2, Move1, Score1) :-
    Score1 > Score2, !.

% 2. Tour de MIN : Move1 est strictement meilleur (plus petit) que Move2
better(MaxPlayer, CurrentPlayer, Move1, Score1, _Move2, Score2, Move1, Score1) :-
    MaxPlayer \== CurrentPlayer,
    Score1 < Score2, !.

% 3. Égalité de score (pour MAX ou MIN) : choix aléatoire à 50%
better(_MaxPlayer, _CurrentPlayer, Move1, Score1, Move2, Score2, BestMove, BestScore) :-
    Score1 =:= Score2,
    random_between(1, 10, RandomRoll),
    (   RandomRoll =< 5
    ->  BestMove = Move1,
        BestScore = Score1
    ;   BestMove = Move2,
        BestScore = Score2
    ), !.

% 4. Sinon (Move2 est strictement meilleur que Move1)
better(_MaxPlayer, _CurrentPlayer, _Move1, _Score1, Move2, Score2, Move2, Score2).

% betterAB : en cas d'égalité, on garde Move1 (évalué en premier, donc valeur fiable)
betterAB(MaxPlayer, MaxPlayer, M1, S1, _M2, S2, M1, S1) :- S1 >= S2, !.
betterAB(MaxPlayer, Cur, M1, S1, _M2, S2, M1, S1) :- MaxPlayer \== Cur, S1 =< S2, !.
betterAB(_, _, _, _, M2, S2, M2, S2).
% 1. Cas d'arrêt : profondeur atteinte, victoire déjà acquise ou match nul
alphaBeta(Depth, Board, MaxPlayer, _CurrentPlayer, 0, Score,_,_) :-
    (   Depth =:= 0
    ;   hasWon(Board, x)
    ;   hasWon(Board, o)
    ;   gameOver(Board)
    ),
    evaluate(Board, MaxPlayer, Score), !.

% 2. Cas récursif : exploration des coups valides au niveau courant
alphaBeta(Depth, Board, MaxPlayer, CurrentPlayer, BestMove,BestScore,Alpha,Beta) :-
    Depth > 0,
    validMoves(Board, AvailableMoves),
    AvailableMoves \= [],
    bestAB(Depth, Board, MaxPlayer, CurrentPlayer, AvailableMoves, BestMove, BestScore, Alpha, Beta), !.
% best(+Depth, +Board, +MaxPlayer, +CurrentPlayer, +AvailableMoves, -BestMove, -BestScore)
% Parcourt la liste des colonnes jouables AvailableMoves pour CurrentPlayer,
% simule chaque coup, appelle minimax au niveau suivant et retient le meilleur coup via better/8.


% 1. Max Cas de base : il ne reste qu'un seul coup candidat dans la liste
bestAB(Depth, Board, MaxPlayer, MaxPlayer, [SingleMove], SingleMove, MoveScore, Alpha, Beta) :-
    playMove(Board, SingleMove, NextBoard, MaxPlayer),
    changePlayer(MaxPlayer, NextPlayer),
    NextDepth is Depth - 1,
    alphaBeta(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, MoveScore, Alpha, Beta), !.

% 2.Max Cas récursif : plusieurs coups candidats dans la liste [FirstMove | RemainingMoves]
bestAB(Depth, Board, MaxPlayer, MaxPlayer, [FirstMove | RemainingMoves], BestMove, BestScore, Alpha, Beta) :-
  playMove(Board,FirstMove, NextBoard, MaxPlayer),
  changePlayer(MaxPlayer, NextPlayer),
  NextDepth is Depth - 1,
  alphaBeta(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, MoveScore, Alpha, Beta),
  ( MoveScore >= Beta
  -> (BestScore = MoveScore,
    BestMove = FirstMove)
  ;
    (NewAlpha is max(Alpha, MoveScore),
    bestAB(Depth,Board, MaxPlayer, MaxPlayer, RemainingMoves, BestRemainingMove, BestRemainingScore, NewAlpha, Beta),
    betterAB(MaxPlayer, MaxPlayer, FirstMove, MoveScore, BestRemainingMove, BestRemainingScore, BestMove, BestScore)
    )
  ).

% 1. Min Cas de base : il ne reste qu'un seul coup candidat dans la liste
bestAB(Depth, Board, MaxPlayer, CurrentPlayer, [SingleMove], SingleMove, MoveScore, Alpha, Beta) :-
    MaxPlayer \== CurrentPlayer,
    playMove(Board, SingleMove, NextBoard, CurrentPlayer),
    changePlayer(CurrentPlayer, NextPlayer),
    NextDepth is Depth - 1,
    alphaBeta(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, MoveScore, Alpha, Beta), !.

% 2.Min Cas récursif : plusieurs coups candidats dans la liste [FirstMove | RemainingMoves]
bestAB(Depth, Board, MaxPlayer, CurrentPlayer, [FirstMove | RemainingMoves], BestMove, BestScore, Alpha, Beta) :-
    MaxPlayer \== CurrentPlayer,
    playMove(Board, FirstMove, NextBoard, CurrentPlayer),
    changePlayer(CurrentPlayer, NextPlayer),
    NextDepth is Depth - 1,
    alphaBeta(NextDepth, NextBoard, MaxPlayer, NextPlayer, _IgnoredNextMove, FirstScore, Alpha, Beta),
    (Alpha >= FirstScore
      -> (BestScore = FirstScore,
        BestMove = FirstMove)
      ;
        (NewBeta is min(FirstScore, Beta),
        bestAB(Depth, Board, MaxPlayer, CurrentPlayer, RemainingMoves, BestRemainingMove, BestRemainingScore, Alpha, NewBeta),
        betterAB(MaxPlayer, CurrentPlayer, FirstMove, FirstScore, BestRemainingMove, BestRemainingScore, BestMove, BestScore)
        )
      ).

% evaluate(+Board, +MaxPlayer, -Score)
% Attribue un score au plateau Board du point de vue de MaxPlayer
evaluate(Board, MaxPlayer, Score) :-
    changePlayer(MaxPlayer, OpponentPlayer),
    (   hasWon(Board, MaxPlayer)
    ->  Score = 10000
    ;   hasWon(Board, OpponentPlayer)
    ->  Score = -10000
    ;   gameOver(Board)
    ->  Score = 0
    ;   evaluateAllAlignments(Board, MaxPlayer, OpponentPlayer, Score)
    ).

% --- Évaluation des fenêtres de 4 cases alignées ---
evaluateAllAlignments(Board, MaxPlayer, OpponentPlayer, TotalScore) :-
    findall(FourCellsWindow, alignmentWindow(Board, FourCellsWindow), AllWindows), %Trouve tous les alignements de 4
    sumWindowScores(AllWindows, MaxPlayer, OpponentPlayer, 0, TotalScore).

sumWindowScores([], _MaxPlayer, _OpponentPlayer, AccumulatedScore, AccumulatedScore).

sumWindowScores([CurrentWindow | RemainingWindows], MaxPlayer, OpponentPlayer, AccumulatedScore, TotalScore) :-
    scoreSingleWindow(CurrentWindow, MaxPlayer, OpponentPlayer, WindowScore),
    UpdatedScore is AccumulatedScore + WindowScore,
    sumWindowScores(RemainingWindows, MaxPlayer, OpponentPlayer, UpdatedScore, TotalScore)
    .

% Barème d'une fenêtre de 4 cases alignées
scoreSingleWindow(FourCellsWindow, MaxPlayer, OpponentPlayer, WindowScore) :-
    countOccurrences(MaxPlayer, FourCellsWindow, MaxTokensCount),
    countOccurrences(OpponentPlayer, FourCellsWindow, OpponentTokensCount),
    countOccurrences('?', FourCellsWindow, EmptyCellsCount),
    (   MaxTokensCount =:= 3, EmptyCellsCount =:= 1 -> WindowScore = 10   % 3 pions alliés + 1 case libre
    ;   MaxTokensCount =:= 2, EmptyCellsCount =:= 2 -> WindowScore = 3    % 2 pions alliés + 2 cases libres
    ;   OpponentTokensCount =:= 3, EmptyCellsCount =:= 1 -> WindowScore = -12  % Menace adverse imminente
    ;   OpponentTokensCount =:= 2, EmptyCellsCount =:= 2 -> WindowScore = -3
    ;   WindowScore = 0                                                     % Fenêtre mixte (bloquée) ou vide
    ).

countOccurrences(TargetToken, CellList, OccurrencesCount) :-
    include(==(TargetToken), CellList, MatchingCells),
    length(MatchingCells, OccurrencesCount)
    .

% --- Extraction des fenêtres de 4 cases sur le plateau 7x6 ---
getCell(Board, ColIndex, RowIndex, CellValue) :-
    nth1(ColIndex, Board, ColumnList),
    nth1(RowIndex, ColumnList, CellValue)
    .

% Fenêtres verticales (4 lignes consécutives dans une même colonne)
alignmentWindow(Board, [Cell1, Cell2, Cell3, Cell4]) :-
    between(1, 7, ColIndex),
    between(1, 3, RowIndex),
    Row2 is RowIndex + 1,
    Row3 is RowIndex + 2,
    Row4 is RowIndex + 3,
    getCell(Board, ColIndex, RowIndex, Cell1),
    getCell(Board, ColIndex, Row2, Cell2),
    getCell(Board, ColIndex, Row3, Cell3),
    getCell(Board, ColIndex, Row4, Cell4)
    .

% Fenêtres horizontales (4 colonnes consécutives sur une même ligne)
alignmentWindow(Board, [Cell1, Cell2, Cell3, Cell4]) :-
    between(1, 4, ColIndex),
    between(1, 6, RowIndex),
    Col2 is ColIndex + 1,
    Col3 is ColIndex + 2,
    Col4 is ColIndex + 3,
    getCell(Board, ColIndex, RowIndex, Cell1),
    getCell(Board, Col2, RowIndex, Cell2),
    getCell(Board, Col3, RowIndex, Cell3),
    getCell(Board, Col4, RowIndex, Cell4)
    .

% Fenêtres diagonales montantes (/)
alignmentWindow(Board, [Cell1, Cell2, Cell3, Cell4]) :-
    between(1, 4, ColIndex),
    between(1, 3, RowIndex),
    Col2 is ColIndex + 1, Col3 is ColIndex + 2, Col4 is ColIndex + 3,
    Row2 is RowIndex + 1, Row3 is RowIndex + 2, Row4 is RowIndex + 3,
    getCell(Board, ColIndex, RowIndex, Cell1),
    getCell(Board, Col2, Row2, Cell2),
    getCell(Board, Col3, Row3, Cell3),
    getCell(Board, Col4, Row4, Cell4)
    .

% Fenêtres diagonales descendantes (\)
alignmentWindow(Board, [Cell1, Cell2, Cell3, Cell4]) :-
    between(1, 4, ColIndex),
    between(4, 6, RowIndex),
    Col2 is ColIndex + 1, Col3 is ColIndex + 2, Col4 is ColIndex + 3,
    Row2 is RowIndex - 1, Row3 is RowIndex - 2, Row4 is RowIndex - 3,
    getCell(Board, ColIndex, RowIndex, Cell1),
    getCell(Board, Col2, Row2, Cell2),
    getCell(Board, Col3, Row3, Cell3),
    getCell(Board, Col4, Row4, Cell4)
    .



% to change ia model, just change the predicate called by ia
% ia(+Model, +Board, -Move, +Player)
ia(random, Board, Move, Player)     :- randomIA(Board, Move, Player).
ia(wandb, Board, Move, Player)      :- wAndB(Board, Move, Player).
ia(minmax, Board, Move, Player)     :- minmaxIA(Board, Move, Player).
ia(montecarlo, Board, Move, Player) :- monteCarloIA(Board, Move, Player).
ia(alphabeta, Board, Move, Player)  :- alphaBetaIA(Board, Move, Player).

ia(Board, Move, Player) :-
    monteCarloIA(Board, Move, Player)
    .
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     MAIN PROGRAM
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

run :-
    hello,
    play(x),
    goodbye.

hello :-
    retractall(board(_)),
    retractall(player(_, _)),
    asserta(board([ ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'] ])),
    nl, writeln('=== PUISSANCE 4 ==='),
    read_players.

read_players :-
    nl, write('Nombre de joueurs humains (0, 1 ou 2) ? '),
    read_input(N),
    set_players(N).

choose_ai(Player, AI) :-
    repeat,
    nl, write('Choisir l\'IA pour '), write(Player),
    writeln(' (1: random, 2: wAndB, 3: MinMax, 4: MonteCarlo, 5: AlphaBeta) : '),
    read_input(Choice),
    map_ai(Choice, AI), !.

map_ai(1, random).
map_ai(2, wandb).
map_ai(3, minmax).
map_ai(4, montecarlo).
map_ai(5, alphabeta).

set_players(0) :-
    choose_ai(x, AI_X),
    choose_ai(o, AI_O),
    asserta(player(x, AI_X)),
    asserta(player(o, AI_O)), !.

set_players(1) :-
    nl, write('Voulez-vous jouer x ou o (x commence) ? '),
    read_input(M),
    human_playing(M), !.

set_players(2) :-
    asserta(player(x, human)),
    asserta(player(o, human)), !.

set_players(_) :-
    writeln('Entree invalide. Tapez 0, 1 ou 2.'),
    read_players.

human_playing(M) :-
    (M == 'x' ; M == 'X'),
    choose_ai(o, AI_O),
    asserta(player(x, human)),
    asserta(player(o, AI_O)), !.

human_playing(M) :-
    (M == 'o' ; M == 'O'),
    choose_ai(x, AI_X),
    asserta(player(x, AI_X)),
    asserta(player(o, human)), !.

human_playing(_) :-
    writeln('Entree invalide. Tapez x ou o.'),
    set_players(1).

goodbye :-
    retractall(board(_)),
    retractall(player(_, _)),
    read_play_again(V), !,
    (V == 'Y' ; V == 'y'), !,
    run.
goodbye. % Termine proprement si l'utilisateur répond N

read_play_again(V) :-
    nl, write('Rejouer (y/n) ? '),
    read_input(V),
    (V == 'y' ; V == 'Y' ; V == 'n' ; V == 'N'), !.
read_play_again(V) :-
    writeln('Veuillez entrer y. ou n.'),
    read_play_again(V).

chooseMove(human, Board, Move, Player) :-
    repeat,
    write('Joueur '), write(Player), write(', choisissez une colonne (1-7) : '),
    read_input(Move),
    integer(Move),
    validMove(Board, Move), !.

chooseMove(AI, Board, Move, Player) :-
    AI \== human,
    write('L\'ordinateur ('), write(AI), writeln(') reflechit...'),
    ia(AI, Board, Move, Player),
    write('L\'ordinateur ('), write(AI), write(') joue en colonne '), writeln(Move).

play(Player) :-
    board(Board),
    displayBoard,
    nl, write('Tour de : '), writeln(Player),
    player(Player, Type),
    chooseMove(Type, Board, Move, Player),
    playMove(Board, Move, NewBoard, Player),
    applyIt(Board, NewBoard),
    (   gagne(NewBoard, Move, Player)
    ->  displayBoard,
        write(Player), writeln(' gagne !'),
        !
    ;   gameOver(NewBoard)
    ->  displayBoard,
        writeln('Match nul !'),
        !
    ;   changePlayer(Player, NextPlayer),
        play(NextPlayer)
    ).

init :-
    retractall(board(_)),
    retractall(player(_, _)),
    asserta(player(x, computer)),
    asserta(player(o, computer)),
    asserta(board([ ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'],
                    ['?','?','?','?','?','?'] ])),
    play(x).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     MODE TOURNOI (IA vs IA)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% tournoi(+IA1, +IA2, +NbMatchs)
% Exemple d'appel : ?- tournoi(minmax, montecarlo, 20).
tournoi(IA1, IA2, NbMatchs) :-
    nl,
    afficher_progression(0, NbMatchs),
    jouer_serie(NbMatchs, NbMatchs, IA1, IA2, 0, 0, 0, Vic1, Vic2, Nuls),
    nl, nl, writeln('===================================='),
    format('Resultat du tournoi (~w matchs) :~n', [NbMatchs]),
    format(' - Victoires ~w (x) : ~w~n', [IA1, Vic1]),
    format(' - Victoires ~w (o) : ~w~n', [IA2, Vic2]),
    format(' - Matchs nuls       : ~w~n', [Nuls]),
    writeln('====================================').

% Boucle sur le nombre de matchs restants (avec TotalMatchs pour la barre)
jouer_serie(0, _, _, _, Vic1, Vic2, Nuls, Vic1, Vic2, Nuls) :- !.
jouer_serie(N, TotalMatchs, IA1, IA2, Acc1, Acc2, AccN, Vic1, Vic2, Nuls) :-
    N > 0,
    InitBoard = [ ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'],
                  ['?','?','?','?','?','?'] ],
    match_silencieux(InitBoard, x, IA1, IA2, Vainqueur),
    (   Vainqueur == x   -> Acc1_suiv is Acc1 + 1, Acc2_suiv = Acc2,       AccN_suiv = AccN
    ;   Vainqueur == o   -> Acc1_suiv = Acc1,       Acc2_suiv is Acc2 + 1, AccN_suiv = AccN
    ;   /* match nul */     Acc1_suiv = Acc1,       Acc2_suiv = Acc2,       AccN_suiv is AccN + 1
    ),
    N1 is N - 1,
    Joues is TotalMatchs - N1,
    afficher_progression(Joues, TotalMatchs),
    jouer_serie(N1, TotalMatchs, IA1, IA2, Acc1_suiv, Acc2_suiv, AccN_suiv, Vic1, Vic2, Nuls).

% Barre de progression dynamique sur 20 blocs : [##########----------] 50% (10/20)
afficher_progression(Joues, Total) :-
    Total > 0,
    Pourcent is (Joues * 100) // Total,
    BlocsPleins is (Joues * 20) // Total,
    BlocsVides is 20 - BlocsPleins,
    repeter_char('#', BlocsPleins, StrPleins),
    repeter_char('-', BlocsVides, StrVides),
    format('\rProgression : [~w~w] ~w% (~w/~w)', [StrPleins, StrVides, Pourcent, Joues, Total]),
    flush_output.

repeter_char(_, 0, "") :- !.
repeter_char(Char, N, Str) :-
    N > 0,
    N1 is N - 1,
    repeter_char(Char, N1, SubStr),
    string_concat(Char, SubStr, Str).

% Déroulement d'une partie sans affichage ni modification de la base dynamique
match_silencieux(Board, Player, IA_X, IA_O, Vainqueur) :-
    (Player == x -> CurrentIA = IA_X ; CurrentIA = IA_O),
    ia(CurrentIA, Board, Move, Player),
    playMove(Board, Move, NewBoard, Player),
    (   gagne(NewBoard, Move, Player)
    ->  Vainqueur = Player
    ;   gameOver(NewBoard)
    ->  Vainqueur = nul
    ;   changePlayer(Player, NextPlayer),
        match_silencieux(NewBoard, NextPlayer, IA_X, IA_O, Vainqueur)
    ).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% End of program
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%