my @a; my $r = \$a[3]; $$r = 'z'; print scalar(@a), " $a[3]\n";
