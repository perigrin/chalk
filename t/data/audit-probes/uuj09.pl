use v5.38; use experimental 'class'; class P { my $next = 1; field $id = $next++; method id { $id } } my @o = map { P->new } 1..2; say join(",", map { $_->id } @o);
