package L { sub new { bless { m => {} }, shift } sub map_ { $_[0]{m} } } package main; my $l = L->new; $l->map_->{a} = 1; ${ $l->map_ }{b} = 2; print join(",", sort keys $l->map_->%*), "\n";
