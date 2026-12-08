sub tot { my $t = 0; $t += $_ for @_; $_[0] = $t; $t } my @a = (1, 2, 3); my $r = tot(@a); print "$r @a\n";
