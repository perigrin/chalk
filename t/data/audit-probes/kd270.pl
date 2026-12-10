my $o = { list => [] }; sub add { my ($self, %a) = @_; push @{ $self->{list} }, $a{v}; $self->{count}++; $self } add($o, v => 1); add($o, v => 2); print "@{$o->{list}} $o->{count}\n";
