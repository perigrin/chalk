my @w = qw(aa ba ca); my @r = map { s/a/b/; $_ } @w; print "@w|@r\n";
