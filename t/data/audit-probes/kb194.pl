my $h = { list => [] }; my $l = $h->{list}; push @$l, 'x'; $h->{list} = []; push $h->{list}->@*, 'y'; print "@$l ", scalar($h->{list}->@*), "\n";
