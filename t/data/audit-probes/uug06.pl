use v5.38; my $f = sub ($x ||= "d") { $x }; say $f->(""), $f->("v"), $f->(0);
