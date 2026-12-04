my $s = "a-b_c d"; my $t = join "", map { ucfirst } split /[-_ ]/, $s; (my $u = $s) =~ s/[-_ ](\w)/\U$1/g; (my $v = "fooBarBaz") =~ s/([A-Z])/_\l$1/g; print "$t $u $v\n";
