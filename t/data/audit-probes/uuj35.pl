use v5.38; use experimental 'class'; class P { field $x :param; ADJUST { print "adj$x;" } } P->new(x => 1); P->new(x => 2); say "";
