use v5.38; use experimental 'class'; class E { field $n :param; method n { $n } } my %m = map { $_ => E->new(n => uc $_) } qw(a b); say join ",", map { $m{$_}->n } sort keys %m;
