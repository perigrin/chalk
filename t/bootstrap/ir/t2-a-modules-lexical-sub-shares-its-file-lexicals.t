# ABOUTME: A module's file-level `my sub` (in a class block) sharing a file lexical: read at its CHECK
# ABOUTME: value, stored through its cell across calls -- the program runs as under perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm: `my sub on_chain`
# reading `my %ORDERED_READ`, inside the class block).

my $dir = Chalk::Test::Temp->dir;
my sub tap ( $mod, $prog ) {
    open my $m, '>', "$dir/LexSubMod.pm" or die $!;
    print $m $mod; close $m;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare( $pl, inc => [$dir] );
}

my $prog = qq{use v5.42; use LexSubMod; my \$o = LexSubMod->new; print \$o->m(21), " | ", \$o->m(1), "\\n";\n};
my @same = (
    [ <<'EOF', 'a lexical sub reading a file hash' ],
use v5.42; use experimental 'class';
class LexSubMod {
    my %K = map { ( $_ => 1 ) } qw(a b);
    my sub look($x) { return $x * 2 + ( $K{a} // 0 ) }
    method m($y) { return look($y) }
}
1;
EOF
    [ <<'EOF', 'one storing a file scalar: the count carries across calls' ],
use v5.42; use experimental 'class';
class LexSubMod {
    my $count = 0;
    my %K = map { ( $_ => 1 ) } qw(a b);
    my sub bump($x) { $count++; return $x * 2 + ( $K{a} // 0 ) }
    method m($y) { return bump($y) . " " . bump($y) . " $count" }
}
1;
EOF
    [ <<'EOF', 'lexical subs calling lexical subs' ],
use v5.42; use experimental 'class';
class LexSubMod {
    my sub twice($x) { return $x * 2 }
    my sub also($x) { return twice($x) + 1 }
    method m($y) { return also($y) }
}
1;
EOF
    # (WireReads.pm's target_class: `my ( $op, $f ) = ( ... )`, its own mys)
    [ <<'EOF', 'a lexical sub with list-assigned mys of its own' ],
use v5.42; use experimental 'class';
class LexSubMod {
    my sub _f($n) { return $n->{fields} // {} }
    my sub pair($t) {
        return 'skip' unless $t;
        my ( $op, $f ) = ( $t->{op}, _f($t) );
        return 'element' if $op eq 'Subscript';
        return $op . ( $f->{k} // '-' );
    }
    method m($y) { my %c = map { ( pair($_) => 1 ) } ( { op => 'Subscript' }, { op => 'X', fields => { k => $y } }, undef ); return join ',', sort keys %c }
}
1;
EOF
    # (WireReads.pm's check: closures calling `_f`, which perl captures, unread)
    [ <<'EOF', 'a closure in a method calling a lexical sub' ],
use v5.42; use experimental 'class';
class LexSubMod {
    my sub _f($n) { return $n * 2 }
    method m($y) { my $k = 1; my $g = sub ($x) { _f($x) + $k }; return $g->($y) . ',' . $g->( $y + 1 ) }
}
1;
EOF
);
for my $case (@same) {
    my ( $mod, $name ) = @$case;
    my $r = tap( $mod, $prog );
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
