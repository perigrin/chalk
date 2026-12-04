my @a = (1, 2, 3); (@a > 2 ? $a[0] : $a[1]) = "T"; my %h; ($h{a} //= []) ; push @{$h{a}}, 1; my $r = \(@a > 5 ? $a[0] : $a[1]); $$r = "R"; print "@a", scalar(@{$h{a}}), "\n";
