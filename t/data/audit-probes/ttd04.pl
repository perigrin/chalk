use v5.38; use experimental 'class'; my $n = 0; class P { field $id = ++$n; method id { $id } } my @o = map { P->new } 1..3; say join(",", map { $_->id } @o), $n;
