use v5.38; my @a = (1, 5, 9); my @r = grep { 2 < $_ < 9 } @a; say "@r";
