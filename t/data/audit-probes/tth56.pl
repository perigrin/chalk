my $s = "aXbXc"; my $n = ($s =~ s/X/-/g); my $t = join "", map { uc } split /-/, $s; my $p = "x" . "-" x $n . "y"; print "$s $n $t $p\n";
