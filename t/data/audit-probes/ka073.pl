use v5.38; use experimental 'class'; class X { method a { 'a' } method b { 'b' } } my $x = X->new; say join ",", map { my $m = $x->can($_); $m ? $x->$m() : '-' } qw(a c b);
