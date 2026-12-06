package V; use overload '""' => sub { "s" }; sub new { bless {}, shift } package main; my $o = V->new; print overload::StrVal($o) =~ /^V=HASH/ ? "strval" : "no", "\n";
