use v5.38; my @l = grep { 2 <= $_ <= 4 } 1..5; say "@l"; my $c = grep { 0 < $_ < 2 } 1..5; say $c;
