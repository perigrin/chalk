my @a; $a[2] = 'c'; my $c = grep { defined } @a; print scalar(@a), " $c\n";
