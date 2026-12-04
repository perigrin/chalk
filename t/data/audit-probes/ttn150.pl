my $x = "a"; my %h = (k => ($x =~ s/z/b/r), j => ($x = 9)); print "$h{k}$h{j}\n";
