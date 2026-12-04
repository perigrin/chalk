my $s = "a1b2c3"; (my $t = $s) =~ s/(\d)/$1 * 2/ge; (my $u = $s) =~ s/(\w)(\d)/$2$1/g; (my $v = $s) =~ s/\d//g; my $n = ($s =~ s/\d/#/g); print "$t $u $v $n $s\n";
