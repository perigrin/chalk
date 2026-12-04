my $x = "a"; my $r = \($x =~ s/z/y/r); $$r = "changed"; print "$x\n";
