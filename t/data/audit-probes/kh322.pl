my @a = ('b', 'a'); my @s = sort { my $r = \$a; $$r .= '.' unless $$r =~ /\./; $a cmp $b } @a; print "[@a][@s]\n";
