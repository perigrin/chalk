sub apply(&\@) { my ($c, $a) = @_; $_ = $c->($_) for @$a } my @a = (1, 2); apply { $_[0] * 2 } @a; print "@a\n";
