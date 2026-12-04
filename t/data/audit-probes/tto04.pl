my $x = 1; my %t = (g => sub { undef $x; $_[0] // "u" }); print $t{g}->($x), "\n";
