use v5.38; use experimental 'class'; class P { ADJUST { print "one;" } } my $o = P->new; say ref $o;
