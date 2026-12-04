use v5.38; use experimental 'class'; class P { field $x :param :reader; field $y :param :reader = 7; } my $p = P->new(x => 1); say $p->x, $p->y;
