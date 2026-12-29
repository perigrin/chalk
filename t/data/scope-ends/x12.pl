use v5.42; no warnings;
our $n = 0; package S { sub DESTROY ($s) { $n++ } } my %h; $h{a} = bless [], "S"; my $b = $n; %h = (); print "$b$n\n";
