my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $t = reverse $s; $s = reverse $s; my @l = reverse('ab', 'cd'); print "$s $t @l\n";
