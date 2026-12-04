my $n = 3; my $t = <<~EOT;
    indented $n
      more
    done
    EOT
print $t, length($t), "\n";
