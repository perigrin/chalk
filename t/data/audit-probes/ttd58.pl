use v5.38; my $n = 0; my $w = sub { $n++ }; BEGIN { } $w->() for 1..2; say $n;
