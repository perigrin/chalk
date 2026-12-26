# ABOUTME: End-to-end void method call in a runtime-conditional branch arm:
# ABOUTME: `$c->inc if $x>3` must execute the call when taken (lli == perl).

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI  = Chalk::CodeGen::Harness::LLI->lli;

plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found" unless -x $PERL;

use Chalk::IR::Loader ();
use Chalk::Target::LLVM ();
use Chalk::IR::NodeFactory;

# Append a Print of the returned value onto the graph's EXISTING control chain,
# after the last effect, and return Undef instead: a program's observable
# contract is what it prints. The brackets separate "printed the empty string"
# from "printed nothing at all".
sub print_program ($ret) {
    my $val  = $ret->inputs->[0];
    my $repr = $val->stamp_name || 'Int';
    my $f    = Chalk::IR::NodeFactory->new;
    my $str = $repr eq 'Str' ? $val : do {
        my $c = $f->make( 'Coerce',
            inputs => [$val], from_repr => $repr, to_repr => 'Str' );
        $c->set_stamp( Chalk::MOP::Type->named('Str') );
        $c;
    };
    my $lb = $f->make( 'Constant', value => '[', const_type => 'string' );
    $lb->set_stamp( Chalk::MOP::Type->named('Str') );
    my $rb = $f->make( 'Constant', value => ']', const_type => 'string' );
    $rb->set_stamp( Chalk::MOP::Type->named('Str') );
    my $print = $f->make( 'Print', inputs => [ $lb, $str, $rb ] );
    $print->set_control_in( $ret->control_in );
    my $u = $f->make( 'Constant', value => undef, const_type => 'undef' );
    $u->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $nret = $f->make_cfg( 'Return', inputs => [$u] );
    $nret->set_control_in($print);
    return $nret;
}

# Drive class decls + a main::corpus_case sub through B::SoN (package=main) ->
# Chalk load -> LLVM lower -> lli. Returns ('value',$out)/('gap',$e)/('err',$m).
sub lower_and_run ($program) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    print $fh $program;
    close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    return ( 'err', 'no wire' ) unless $json =~ /\S/;
    my $graphs = Chalk::IR::Loader->load($json);
    my $mop = (values %$graphs)[0]->mop;
    my $g = $graphs->{'main::corpus_case'} or return ( 'err', 'no graph' );
    my $ll = eval {
        Chalk::Target::LLVM->lower( print_program( $g->returns->[0] ),
            ( defined $mop ? ( mop => $mop ) : () ) );
    };
    return ( 'gap', $@ ) if $@;
    my ( $lfh, $lltmp ) = Chalk::Test::Temp->file('.ll');
    print $lfh $ll;
    close $lfh;
    my $out = qx($LLI $lltmp 2>&1);
    return ( 'value', $out );
}

# The same program under real perl (calling corpus_case) as the oracle.
sub perl_val ($program) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    print $fh $program,
      qq{\nmy \$r = main::corpus_case();\n}
      . qq{print "[", ( \$r // "" ), "]";\n};
    close $fh;
    my $out = qx($PERL $tmp 2>&1);
    return $out;
}

my $HEAD = <<'PL';
use feature 'class';
no warnings 'experimental::class';
class Counter {
    field $n :param = 0;
    method inc { $n = $n + 1 }
    method val { return $n }
}
package main;
PL

# label, corpus_case body, expected int
my @CASES = (
    [ 'postfix-if taken     (x=5>3 -> 11)',
      'my $c = Counter->new(n => 10); my $x = 5; $c->inc if $x > 3; $c->val', 11 ],
    [ 'postfix-if not-taken (x=2>3 -> 10)',
      'my $c = Counter->new(n => 10); my $x = 2; $c->inc if $x > 3; $c->val', 10 ],
    [ 'block-if taken       (x=5>3 -> 11)',
      'my $c = Counter->new(n => 10); my $x = 5; if ($x > 3) { $c->inc } $c->val', 11 ],
    [ 'block-if not-taken   (x=2>3 -> 10)',
      'my $c = Counter->new(n => 10); my $x = 2; if ($x > 3) { $c->inc } $c->val', 10 ],
    [ 'postfix-unless taken (x=2, unless x>3 -> 11)',
      'my $c = Counter->new(n => 10); my $x = 2; $c->inc unless $x > 3; $c->val', 11 ],
    [ 'postfix-unless not   (x=5, unless x>3 -> 10)',
      'my $c = Counter->new(n => 10); my $x = 5; $c->inc unless $x > 3; $c->val', 10 ],
    [ 'two-call arm taken   (x=5>3 -> 12)',
      'my $c = Counter->new(n => 10); my $x = 5; if ($x > 3) { $c->inc; $c->inc } $c->val', 12 ],
);

for my $case (@CASES) {
    my ( $label, $body, $want ) = @$case;
    my $prog = $HEAD . qq{sub corpus_case { $body }\n};
    subtest $label => sub {
        my ( $kind, $out ) = lower_and_run($prog);
        is( $kind, 'value', 'lowered (not a GAP)' ) or diag($out);
        is( $out, "[$want]", "lli returns $want" );
        is( $out, perl_val($prog), 'lli == perl' );
    };
}

done_testing;
