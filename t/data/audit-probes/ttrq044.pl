sub try_(&;@) { my ($t, @h) = @_; my @r = eval { $t->() }; $@ ? $h[0]->($@) : @r } sub catch_(&) { $_[0] } print try_ { die "oops\n" } catch_ { "caught $_[0]" };
