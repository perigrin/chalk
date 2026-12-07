use v5.36; sub tag($n, $t = { n => $n }) { $t->{n} . ref $t } say tag(4);
