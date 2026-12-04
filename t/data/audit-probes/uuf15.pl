use v5.38; use experimental 'class'; class P { field $id; my $next = 1; ADJUST { $id = $next++ } method id { $id } } my @o = map { P->new } 1..3; say join ",", map { $_->id } @o;
