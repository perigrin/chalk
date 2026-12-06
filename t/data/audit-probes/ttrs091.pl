my @a = (1, 2, 3); my @m = grep { $_++ } @a ? @a : (); print "@a\n";
