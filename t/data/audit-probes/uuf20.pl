use v5.38; use experimental 'class'; class P { field $x :param; ADJUST { die "neg\n" if $x < 0 } } my $r = eval { P->new(x => -1); 1 } // "died:$@"; print $r;
