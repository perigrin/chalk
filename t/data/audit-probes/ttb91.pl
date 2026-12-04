my %h = (s => "aab"); for (1..2) { $h{s} =~ /a/g; } print pos($h{s}), "\n";
