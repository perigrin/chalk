use v5.38; use experimental 'class'; my $seq = 10; class P { field $id = $seq++; method id { $id } } my @o = map { P->new } 1..2; say join(",", map { $_->id } @o), $seq;
