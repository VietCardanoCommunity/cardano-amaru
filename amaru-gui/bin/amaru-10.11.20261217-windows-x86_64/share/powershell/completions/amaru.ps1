
using namespace System.Management.Automation
using namespace System.Management.Automation.Language

Register-ArgumentCompleter -Native -CommandName 'amaru' -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    $commandElements = $commandAst.CommandElements
    $command = @(
        'amaru'
        for ($i = 1; $i -lt $commandElements.Count; $i++) {
            $element = $commandElements[$i]
            if ($element -isnot [StringConstantExpressionAst] -or
                $element.StringConstantType -ne [StringConstantType]::BareWord -or
                $element.Value.StartsWith('-') -or
                $element.Value -eq $wordToComplete) {
                break
        }
        $element.Value
    }) -join ';'

    $completions = @(switch ($command) {
        'amaru' {
            [CompletionResult]::new('--color', '--color', [CompletionResultType]::ParameterName, 'Control color output')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('-V', '-V ', [CompletionResultType]::ParameterName, 'Print version')
            [CompletionResult]::new('--version', '--version', [CompletionResultType]::ParameterName, 'Print version')
            [CompletionResult]::new('node', 'node', [CompletionResultType]::ParameterValue, 'Manage and operate the Amaru node')
            [CompletionResult]::new('pool', 'pool', [CompletionResultType]::ParameterValue, 'Stake pool operator tools')
            [CompletionResult]::new('transaction', 'transaction', [CompletionResultType]::ParameterValue, 'Offline transaction tools')
            [CompletionResult]::new('peer', 'peer', [CompletionResultType]::ParameterValue, 'Probe remote peers (handshake, tip, peer-share)')
            [CompletionResult]::new('snapshot', 'snapshot', [CompletionResultType]::ParameterValue, 'Manage bootstrap snapshots')
            [CompletionResult]::new('mithril', 'mithril', [CompletionResultType]::ParameterValue, 'Synchronize Amaru using Mithril snapshots')
            [CompletionResult]::new('dev', 'dev', [CompletionResultType]::ParameterValue, 'Developer and debugging tools')
            [CompletionResult]::new('shell-completions', 'shell-completions', [CompletionResultType]::ParameterValue, 'shell-completions')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;node' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('run', 'run', [CompletionResultType]::ParameterValue, 'Run the node in all its glory')
            [CompletionResult]::new('bootstrap', 'bootstrap', [CompletionResultType]::ParameterValue, 'Bootstrap the node with needed data.')
            [CompletionResult]::new('rollback', 'rollback', [CompletionResultType]::ParameterValue, 'Roll the node databases back after a failure (for example a wrongly invalidated block)')
            [CompletionResult]::new('rm', 'rm', [CompletionResultType]::ParameterValue, 'Remove the node''s ledger and chain databases')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;node;run' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--db-ledger-max-extra-snapshots', '--db-ledger-max-extra-snapshots', [CompletionResultType]::ParameterName, 'The maximum number of additional ledger snapshots to keep around')
            [CompletionResult]::new('--operator-kes', '--operator-kes', [CompletionResultType]::ParameterName, 'KES signing key, as raw bytes (legacy cardano-cli `kes.skey` text envelopes are also accepted)')
            [CompletionResult]::new('--operator-cert', '--operator-cert', [CompletionResultType]::ParameterName, 'Operational certificate, as binary CBOR or a legacy cardano-cli `node.cert` text envelope')
            [CompletionResult]::new('--operator-vrf', '--operator-vrf', [CompletionResultType]::ParameterName, 'VRF signing key, as a raw 32-byte seed or an unencrypted cardano-cli `vrf.skey` text envelope')
            [CompletionResult]::new('--software-tag', '--software-tag', [CompletionResultType]::ParameterName, 'Write Amaru''s CIP-0203 producer tag into forged block headers')
            [CompletionResult]::new('--peer', '--peer', [CompletionResultType]::ParameterName, 'Upstream peer addresses to synchronize from')
            [CompletionResult]::new('--peers-listen-on', '--peers-listen-on', [CompletionResultType]::ParameterName, 'The address to listen on for incoming connections')
            [CompletionResult]::new('--peers-max-downstream', '--peers-max-downstream', [CompletionResultType]::ParameterName, 'How many inbound peers to keep')
            [CompletionResult]::new('--peers-max-upstream', '--peers-max-upstream', [CompletionResultType]::ParameterName, 'The maximum number of dynamically selected upstream peers')
            [CompletionResult]::new('--peers-removal-cooldown', '--peers-removal-cooldown', [CompletionResultType]::ParameterName, 'After removing a misbehaving upstream peer, wait this long before allowing it to be re-added')
            [CompletionResult]::new('--peers-sharing', '--peers-sharing', [CompletionResultType]::ParameterName, 'Share peer addresses with peers, and ask peers for theirs')
            [CompletionResult]::new('--peers-snapshot', '--peers-snapshot', [CompletionResultType]::ParameterName, 'Path to a Cardano ledger peer snapshot JSON file (`bigLedgerPools`)')
            [CompletionResult]::new('--peers-mix', '--peers-mix', [CompletionResultType]::ParameterName, 'Using-slot mix formula (floors `!n`, weights `~n`, (optional) half-lives `@Nd`)')
            [CompletionResult]::new('--log-export', '--log-export', [CompletionResultType]::ParameterName, 'Also write traces to a file. Repeat for one file per occurrence')
            [CompletionResult]::new('--log-otlp', '--log-otlp', [CompletionResultType]::ParameterName, 'Export OpenTelemetry signals via OTLP; without a value, export all signals')
            [CompletionResult]::new('--tui', '--tui', [CompletionResultType]::ParameterName, 'Show the embedded terminal dashboard in an interactive terminal')
            [CompletionResult]::new('--tui-log-retention', '--tui-log-retention', [CompletionResultType]::ParameterName, 'Maximum in-memory log retention for the TUI')
            [CompletionResult]::new('--submit-api-listen-on', '--submit-api-listen-on', [CompletionResultType]::ParameterName, 'Address for the HTTP transaction submit API')
            [CompletionResult]::new('--pid-export', '--pid-export', [CompletionResultType]::ParameterName, 'Path to the PID file managed by Amaru')
            [CompletionResult]::new('--trace-buffer', '--trace-buffer', [CompletionResultType]::ParameterName, 'Stage graph trace buffer: `min_entries,max_total_bytes` (e.g. `100,1000000`)')
            [CompletionResult]::new('--trace-buffer-dump', '--trace-buffer-dump', [CompletionResultType]::ParameterName, 'Concatenate raw CBOR trace entries to this file when the node shuts down')
            [CompletionResult]::new('--era-history', '--era-history', [CompletionResultType]::ParameterName, 'Path to a JSON era history file overriding the network default')
            [CompletionResult]::new('--consensus-security-param', '--consensus-security-param', [CompletionResultType]::ParameterName, 'The maximum depth of a rollback, also known as the security parameter ''k''')
            [CompletionResult]::new('--epoch-length-scale-factor', '--epoch-length-scale-factor', [CompletionResultType]::ParameterName, 'Multiplier applied to the `consensus_security_param` to determine the epoch length')
            [CompletionResult]::new('--active-slot-coeff-inverse', '--active-slot-coeff-inverse', [CompletionResultType]::ParameterName, 'Inverse of the active slot coefficient (i.e. 1/f);')
            [CompletionResult]::new('--max-lovelace-supply', '--max-lovelace-supply', [CompletionResultType]::ParameterName, 'Maximum supply of Ada, in lovelace (1 Ada = 1,000,000 Lovelace)')
            [CompletionResult]::new('--slots-per-kes-period', '--slots-per-kes-period', [CompletionResultType]::ParameterName, 'Number of slots for a single KES validity period')
            [CompletionResult]::new('--max-kes-evolution', '--max-kes-evolution', [CompletionResultType]::ParameterName, 'Maximum number of KES key evolution. Combined with SLOTS_PER_KES_PERIOD, these values indicates the validity period of a KES key before a new one is required')
            [CompletionResult]::new('--system-start', '--system-start', [CompletionResultType]::ParameterName, 'POSIX time (milliseconds) of the System Start')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--db-chain-automatic-migration', '--db-chain-automatic-migration', [CompletionResultType]::ParameterName, 'Flag to automatically migrate the chain database if needed')
            [CompletionResult]::new('--software-tag-off', '--software-tag-off', [CompletionResultType]::ParameterName, 'Shorthand for `--software-tag false`. `--software-tag-off` remains accepted')
            [CompletionResult]::new('--peers-ephemeral-outbound-port', '--peers-ephemeral-outbound-port', [CompletionResultType]::ParameterName, 'Bind outbound connections to an ephemeral local port instead of the listen port')
            [CompletionResult]::new('--log-json', '--log-json', [CompletionResultType]::ParameterName, 'Emit trace events as structured JSON instead of human-readable text')
            [CompletionResult]::new('--tui-off', '--tui-off', [CompletionResultType]::ParameterName, 'Shorthand for `--tui false`. `--tui-off` remains accepted')
            [CompletionResult]::new('--help-global-parameters', '--help-global-parameters', [CompletionResultType]::ParameterName, 'Show global network parameter overrides, for custom testnets')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;node;bootstrap' {
            [CompletionResult]::new('--epoch', '--epoch', [CompletionResultType]::ParameterName, 'The target bootstrap epoch; this is the epoch Amaru will start from')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--s3-bucket', '--s3-bucket', [CompletionResultType]::ParameterName, 'S3-compatible bucket name')
            [CompletionResult]::new('--s3-endpoint', '--s3-endpoint', [CompletionResultType]::ParameterName, 'S3-compatible endpoint URL')
            [CompletionResult]::new('--s3-region', '--s3-region', [CompletionResultType]::ParameterName, 'S3-compatible region')
            [CompletionResult]::new('--s3-public-url', '--s3-public-url', [CompletionResultType]::ParameterName, 'Public base URL at which uploaded objects are reachable')
            [CompletionResult]::new('--consensus-security-param', '--consensus-security-param', [CompletionResultType]::ParameterName, 'The maximum depth of a rollback, also known as the security parameter ''k''')
            [CompletionResult]::new('--epoch-length-scale-factor', '--epoch-length-scale-factor', [CompletionResultType]::ParameterName, 'Multiplier applied to the `consensus_security_param` to determine the epoch length')
            [CompletionResult]::new('--active-slot-coeff-inverse', '--active-slot-coeff-inverse', [CompletionResultType]::ParameterName, 'Inverse of the active slot coefficient (i.e. 1/f);')
            [CompletionResult]::new('--max-lovelace-supply', '--max-lovelace-supply', [CompletionResultType]::ParameterName, 'Maximum supply of Ada, in lovelace (1 Ada = 1,000,000 Lovelace)')
            [CompletionResult]::new('--slots-per-kes-period', '--slots-per-kes-period', [CompletionResultType]::ParameterName, 'Number of slots for a single KES validity period')
            [CompletionResult]::new('--max-kes-evolution', '--max-kes-evolution', [CompletionResultType]::ParameterName, 'Maximum number of KES key evolution. Combined with SLOTS_PER_KES_PERIOD, these values indicates the validity period of a KES key before a new one is required')
            [CompletionResult]::new('--system-start', '--system-start', [CompletionResultType]::ParameterName, 'POSIX time (milliseconds) of the System Start')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--help-global-parameters', '--help-global-parameters', [CompletionResultType]::ParameterName, 'Show global network parameter overrides, for custom testnets')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;node;rollback' {
            [CompletionResult]::new('--epoch', '--epoch', [CompletionResultType]::ParameterName, 'Roll the ledger back to the beginning of this epoch, then realign the chain store to the resulting ledger tip')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--immutable-tip', '--immutable-tip', [CompletionResultType]::ParameterName, 'Roll the chain store back to the ledger''s immutable tip')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;node;rm' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--wipe-all-dbs', '--wipe-all-dbs', [CompletionResultType]::ParameterName, 'Confirm removal of all node databases')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;node;help' {
            [CompletionResult]::new('run', 'run', [CompletionResultType]::ParameterValue, 'Run the node in all its glory')
            [CompletionResult]::new('bootstrap', 'bootstrap', [CompletionResultType]::ParameterValue, 'Bootstrap the node with needed data.')
            [CompletionResult]::new('rollback', 'rollback', [CompletionResultType]::ParameterValue, 'Roll the node databases back after a failure (for example a wrongly invalidated block)')
            [CompletionResult]::new('rm', 'rm', [CompletionResultType]::ParameterValue, 'Remove the node''s ledger and chain databases')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;node;help;run' {
            break
        }
        'amaru;node;help;bootstrap' {
            break
        }
        'amaru;node;help;rollback' {
            break
        }
        'amaru;node;help;rm' {
            break
        }
        'amaru;node;help;help' {
            break
        }
        'amaru;pool' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate pool cold keys and optional payment and owner/reward stake keys offline')
            [CompletionResult]::new('cert', 'cert', [CompletionResultType]::ParameterValue, 'Manage operational certificates')
            [CompletionResult]::new('cold', 'cold', [CompletionResultType]::ParameterValue, 'Manage pool cold keys and certificate issue counters offline')
            [CompletionResult]::new('kes', 'kes', [CompletionResultType]::ParameterValue, 'Manage hot KES signing keys')
            [CompletionResult]::new('id', 'id', [CompletionResultType]::ParameterValue, 'Manage the stake pool ID')
            [CompletionResult]::new('schedule', 'schedule', [CompletionResultType]::ParameterValue, 'Inspect stake pool schedules')
            [CompletionResult]::new('vrf', 'vrf', [CompletionResultType]::ParameterValue, 'Manage VRF keys')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;create' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--cold-signing-key', '--cold-signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte cold signing seed')
            [CompletionResult]::new('--cold-verification-key', '--cold-verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte cold verification key')
            [CompletionResult]::new('--counter', '--counter', [CompletionResultType]::ParameterName, 'Destination for the binary CBOR issue counter, starting at zero')
            [CompletionResult]::new('--payment-signing-key', '--payment-signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte payment signing seed')
            [CompletionResult]::new('--payment-verification-key', '--payment-verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte payment verification key')
            [CompletionResult]::new('--stake-signing-key', '--stake-signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte owner/reward stake signing seed')
            [CompletionResult]::new('--stake-verification-key', '--stake-verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte owner/reward stake verification key')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;pool;cert' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create an operational certificate offline and advance its cold key''s issue counter')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Inspect an operational certificate and display its fields')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;cert;create' {
            [CompletionResult]::new('--cert', '--cert', [CompletionResultType]::ParameterName, 'Destination for the binary CBOR pair [operational certificate, cold verification key]')
            [CompletionResult]::new('--cold-signing-key', '--cold-signing-key', [CompletionResultType]::ParameterName, 'Cold signing key, as a raw 32-byte seed or an unencrypted cardano-cli text envelope')
            [CompletionResult]::new('--counter', '--counter', [CompletionResultType]::ParameterName, 'Issue counter belonging to the cold key. Updated atomically on issuance')
            [CompletionResult]::new('--kes-period', '--kes-period', [CompletionResultType]::ParameterName, 'Absolute KES period at which the certificate starts; obtain it from the online node')
            [CompletionResult]::new('--kes-verification-key', '--kes-verification-key', [CompletionResultType]::ParameterName, 'KES verification key, as 32 raw bytes or a cardano-cli text envelope')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;pool;cert;inspect' {
            [CompletionResult]::new('--cert', '--cert', [CompletionResultType]::ParameterName, 'Operational certificate to inspect')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;cert;help' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create an operational certificate offline and advance its cold key''s issue counter')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Inspect an operational certificate and display its fields')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;cert;help;create' {
            break
        }
        'amaru;pool;cert;help;inspect' {
            break
        }
        'amaru;pool;cert;help;help' {
            break
        }
        'amaru;pool;cold' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate raw cold keys and a binary CBOR issue counter starting at zero')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;cold;create' {
            [CompletionResult]::new('--counter', '--counter', [CompletionResultType]::ParameterName, 'Destination for the binary CBOR pair [next issue number, cold verification key]')
            [CompletionResult]::new('--signing-key', '--signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte cold signing seed')
            [CompletionResult]::new('--verification-key', '--verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw 32-byte cold verification key')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;pool;cold;help' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate raw cold keys and a binary CBOR issue counter starting at zero')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;cold;help;create' {
            break
        }
        'amaru;pool;cold;help;help' {
            break
        }
        'amaru;pool;kes' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a KES key pair')
            [CompletionResult]::new('period', 'period', [CompletionResultType]::ParameterValue, 'Show the current KES period and how many periods remain before key rotation is required')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;kes;create' {
            [CompletionResult]::new('--signing-key', '--signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw binary KES signing key')
            [CompletionResult]::new('--verification-key', '--verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw binary KES verification key. Not generated if unspecified')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;kes;period' {
            [CompletionResult]::new('--cert', '--cert', [CompletionResultType]::ParameterName, 'Operational certificate used to determine the KES period at which the key was issued')
            [CompletionResult]::new('--slot', '--slot', [CompletionResultType]::ParameterName, 'Current slot number')
            [CompletionResult]::new('--slots-per-kes-period', '--slots-per-kes-period', [CompletionResultType]::ParameterName, 'Number of slots per KES period')
            [CompletionResult]::new('--max-kes-evolutions', '--max-kes-evolutions', [CompletionResultType]::ParameterName, 'Maximum number of KES evolutions before key rotation is required')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;kes;help' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a KES key pair')
            [CompletionResult]::new('period', 'period', [CompletionResultType]::ParameterValue, 'Show the current KES period and how many periods remain before key rotation is required')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;kes;help;create' {
            break
        }
        'amaru;pool;kes;help;period' {
            break
        }
        'amaru;pool;kes;help;help' {
            break
        }
        'amaru;pool;id' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Derive the pool ID from a cold verification key')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;id;inspect' {
            [CompletionResult]::new('--verification-key', '--verification-key', [CompletionResultType]::ParameterName, 'Pool cold verification key (Ed25519)')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;id;help' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Derive the pool ID from a cold verification key')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;id;help;inspect' {
            break
        }
        'amaru;pool;id;help;help' {
            break
        }
        'amaru;pool;schedule' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Export the slots led by a pool in one epoch. By default, this can only go back up to the available ledger snapshots. Run amaru with a higher `--ledger-max-extra-snapshots` if you need access to earlier schedules')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;schedule;inspect' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--epoch', '--epoch', [CompletionResultType]::ParameterName, 'Epoch for which to export the schedule. Defaults to the epoch containing the current time')
            [CompletionResult]::new('--operator-vrf', '--operator-vrf', [CompletionResultType]::ParameterName, 'VRF signing key, as raw bytes or an unencrypted cardano-cli envelope')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--time-utc', '--time-utc', [CompletionResultType]::ParameterName, 'Emit UTC timestamps instead of timestamps in the configured local timezone')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;schedule;help' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Export the slots led by a pool in one epoch. By default, this can only go back up to the available ledger snapshots. Run amaru with a higher `--ledger-max-extra-snapshots` if you need access to earlier schedules')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;schedule;help;inspect' {
            break
        }
        'amaru;pool;schedule;help;help' {
            break
        }
        'amaru;pool;vrf' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a VRF key pair')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Print the Blake2b-256 hash of a VRF verification key')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;vrf;create' {
            [CompletionResult]::new('--signing-key', '--signing-key', [CompletionResultType]::ParameterName, 'Destination for the raw binary VRF signing key. Must not already exist')
            [CompletionResult]::new('--verification-key', '--verification-key', [CompletionResultType]::ParameterName, 'Destination for the raw binary VRF verification key. Must not already exist')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;pool;vrf;inspect' {
            [CompletionResult]::new('--verification-key', '--verification-key', [CompletionResultType]::ParameterName, 'Raw 32-byte VRF verification key generated by `amaru pool vrf create`')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;pool;vrf;help' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a VRF key pair')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Print the Blake2b-256 hash of a VRF verification key')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;vrf;help;create' {
            break
        }
        'amaru;pool;vrf;help;inspect' {
            break
        }
        'amaru;pool;vrf;help;help' {
            break
        }
        'amaru;pool;help' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate pool cold keys and optional payment and owner/reward stake keys offline')
            [CompletionResult]::new('cert', 'cert', [CompletionResultType]::ParameterValue, 'Manage operational certificates')
            [CompletionResult]::new('cold', 'cold', [CompletionResultType]::ParameterValue, 'Manage pool cold keys and certificate issue counters offline')
            [CompletionResult]::new('kes', 'kes', [CompletionResultType]::ParameterValue, 'Manage hot KES signing keys')
            [CompletionResult]::new('id', 'id', [CompletionResultType]::ParameterValue, 'Manage the stake pool ID')
            [CompletionResult]::new('schedule', 'schedule', [CompletionResultType]::ParameterValue, 'Inspect stake pool schedules')
            [CompletionResult]::new('vrf', 'vrf', [CompletionResultType]::ParameterValue, 'Manage VRF keys')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;pool;help;create' {
            break
        }
        'amaru;pool;help;cert' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create an operational certificate offline and advance its cold key''s issue counter')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Inspect an operational certificate and display its fields')
            break
        }
        'amaru;pool;help;cert;create' {
            break
        }
        'amaru;pool;help;cert;inspect' {
            break
        }
        'amaru;pool;help;cold' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate raw cold keys and a binary CBOR issue counter starting at zero')
            break
        }
        'amaru;pool;help;cold;create' {
            break
        }
        'amaru;pool;help;kes' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a KES key pair')
            [CompletionResult]::new('period', 'period', [CompletionResultType]::ParameterValue, 'Show the current KES period and how many periods remain before key rotation is required')
            break
        }
        'amaru;pool;help;kes;create' {
            break
        }
        'amaru;pool;help;kes;period' {
            break
        }
        'amaru;pool;help;id' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Derive the pool ID from a cold verification key')
            break
        }
        'amaru;pool;help;id;inspect' {
            break
        }
        'amaru;pool;help;schedule' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Export the slots led by a pool in one epoch. By default, this can only go back up to the available ledger snapshots. Run amaru with a higher `--ledger-max-extra-snapshots` if you need access to earlier schedules')
            break
        }
        'amaru;pool;help;schedule;inspect' {
            break
        }
        'amaru;pool;help;vrf' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a VRF key pair')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Print the Blake2b-256 hash of a VRF verification key')
            break
        }
        'amaru;pool;help;vrf;create' {
            break
        }
        'amaru;pool;help;vrf;inspect' {
            break
        }
        'amaru;pool;help;help' {
            break
        }
        'amaru;transaction' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('sign', 'sign', [CompletionResultType]::ParameterValue, 'Sign a Conway transaction offline, preserving its body and existing witnesses')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;transaction;sign' {
            [CompletionResult]::new('--transaction', '--transaction', [CompletionResultType]::ParameterName, 'Unsigned or partially signed transaction, as binary CBOR')
            [CompletionResult]::new('--signing-key', '--signing-key', [CompletionResultType]::ParameterName, 'Payment, stake, or pool cold key, as a raw 32-byte Ed25519 seed or cardano-cli text envelope. Repeat this option for each signer')
            [CompletionResult]::new('--output', '--output', [CompletionResultType]::ParameterName, 'Destination for the signed binary CBOR transaction. Existing files are never replaced')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;transaction;help' {
            [CompletionResult]::new('sign', 'sign', [CompletionResultType]::ParameterValue, 'Sign a Conway transaction offline, preserving its body and existing witnesses')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;transaction;help;sign' {
            break
        }
        'amaru;transaction;help;help' {
            break
        }
        'amaru;peer' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('probe', 'probe', [CompletionResultType]::ParameterValue, 'Probe one or more remote nodes over node-to-node (handshake, tip, peer-share, keep-alive ping)')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;peer;probe' {
            [CompletionResult]::new('--ping', '--ping', [CompletionResultType]::ParameterName, 'Measure keep-alive mini-protocol RTT after TCP connect + N2N handshake')
            [CompletionResult]::new('--peer-check', '--peer-check', [CompletionResultType]::ParameterName, 'After peer-share, check each returned peer on one TCP session (connect + N2N handshake)')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Cardano network (selects handshake network magic)')
            [CompletionResult]::new('--requested-version', '--requested-version', [CompletionResultType]::ParameterName, 'Highest N2N version to offer in the handshake (default: current Amaru N2N version)')
            [CompletionResult]::new('--retry', '--retry', [CompletionResultType]::ParameterName, 'Extra attempts after a failed connect, step timeout, or wall-clock `--timeout`')
            [CompletionResult]::new('--timeout', '--timeout', [CompletionResultType]::ParameterName, 'Wall-clock budget for one attempt on one target, from TCP connect start until the session finishes. When `--ping` requests several samples, the gaps between them (`(COUNT - 1) × INTERVAL`) are added on top so multi-ping runs are not cut short. Each `--retry` attempt gets a fresh budget. Step timeouts still apply within this')
            [CompletionResult]::new('--timeout-connect', '--timeout-connect', [CompletionResultType]::ParameterName, 'TCP connect timeout')
            [CompletionResult]::new('--timeout-handshake', '--timeout-handshake', [CompletionResultType]::ParameterName, 'Upper bound on the handshake step. The mini-protocol stops after 10 seconds, and the probe ends then')
            [CompletionResult]::new('--timeout-protocol', '--timeout-protocol', [CompletionResultType]::ParameterName, 'Timeout for chainsync / peer-share / keep-alive replies')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--all', '--all', [CompletionResultType]::ParameterName, 'Run ping, handshake, tip, and peer-share')
            [CompletionResult]::new('--handshake', '--handshake', [CompletionResultType]::ParameterName, 'Query remote offered N2N versions (`MsgQueryReply`) and print them')
            [CompletionResult]::new('--tip', '--tip', [CompletionResultType]::ParameterName, 'Query tip via chain-sync FindIntersect(Origin)')
            [CompletionResult]::new('--peer-share', '--peer-share', [CompletionResultType]::ParameterName, 'Request up to 10 peer-share addresses')
            [CompletionResult]::new('--time-track', '--time-track', [CompletionResultType]::ParameterName, 'Record per-step wall timestamps, deltas, elapsed-from-start, and TCP bytes')
            [CompletionResult]::new('--json', '--json', [CompletionResultType]::ParameterName, 'Emit machine-readable JSON instead of color human output')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;peer;help' {
            [CompletionResult]::new('probe', 'probe', [CompletionResultType]::ParameterValue, 'Probe one or more remote nodes over node-to-node (handshake, tip, peer-share, keep-alive ping)')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;peer;help;probe' {
            break
        }
        'amaru;peer;help;help' {
            break
        }
        'amaru;snapshot' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('epochs', 'epochs', [CompletionResultType]::ParameterValue, 'List available bootstrap starting epochs, one per line in ascending order')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create the three consecutive epoch snapshots needed for bootstrap')
            [CompletionResult]::new('publish', 'publish', [CompletionResultType]::ParameterValue, 'Upload bootstrap snapshots to S3 and update the network index')
            [CompletionResult]::new('reindex', 'reindex', [CompletionResultType]::ParameterValue, 'Rebuild the snapshot index from archives stored in S3')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;snapshot;epochs' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Network to query for published bootstrap snapshots')
            [CompletionResult]::new('--s3-public-url', '--s3-public-url', [CompletionResultType]::ParameterName, 'Public CDN base URL for anonymous snapshot discovery')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;snapshot;create' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--epoch', '--epoch', [CompletionResultType]::ParameterName, 'The target epoch *after* bootstrap')
            [CompletionResult]::new('--dist', '--dist', [CompletionResultType]::ParameterName, 'Distribution directory used for metadata, caches and temporary work files')
            [CompletionResult]::new('--snapshots', '--snapshots', [CompletionResultType]::ParameterName, 'Directory where snapshot archives and materialized snapshot directories are written')
            [CompletionResult]::new('--cardano-node-config', '--cardano-node-config', [CompletionResultType]::ParameterName, 'Directory containing the cardano-node config.json and genesis files')
            [CompletionResult]::new('--cardano-node-db', '--cardano-node-db', [CompletionResultType]::ParameterName, 'Use an existing local cardano-node database instead of downloading via Mithril')
            [CompletionResult]::new('--snapshot', '--snapshot', [CompletionResultType]::ParameterName, 'An optional list of three snapshot points. The option may be repeated')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;snapshot;publish' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--snapshots', '--snapshots', [CompletionResultType]::ParameterName, 'Directory containing the local snapshot archives to publish')
            [CompletionResult]::new('--s3-bucket', '--s3-bucket', [CompletionResultType]::ParameterName, 'S3-compatible bucket name')
            [CompletionResult]::new('--s3-endpoint', '--s3-endpoint', [CompletionResultType]::ParameterName, 'S3-compatible endpoint URL')
            [CompletionResult]::new('--s3-region', '--s3-region', [CompletionResultType]::ParameterName, 'S3-compatible region')
            [CompletionResult]::new('--s3-public-url', '--s3-public-url', [CompletionResultType]::ParameterName, 'Public base URL at which uploaded objects are reachable')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;snapshot;reindex' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--s3-bucket', '--s3-bucket', [CompletionResultType]::ParameterName, 'S3-compatible bucket name')
            [CompletionResult]::new('--s3-endpoint', '--s3-endpoint', [CompletionResultType]::ParameterName, 'S3-compatible endpoint URL')
            [CompletionResult]::new('--s3-region', '--s3-region', [CompletionResultType]::ParameterName, 'S3-compatible region')
            [CompletionResult]::new('--s3-public-url', '--s3-public-url', [CompletionResultType]::ParameterName, 'Public base URL at which uploaded objects are reachable')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;snapshot;help' {
            [CompletionResult]::new('epochs', 'epochs', [CompletionResultType]::ParameterValue, 'List available bootstrap starting epochs, one per line in ascending order')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create the three consecutive epoch snapshots needed for bootstrap')
            [CompletionResult]::new('publish', 'publish', [CompletionResultType]::ParameterValue, 'Upload bootstrap snapshots to S3 and update the network index')
            [CompletionResult]::new('reindex', 'reindex', [CompletionResultType]::ParameterValue, 'Rebuild the snapshot index from archives stored in S3')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;snapshot;help;epochs' {
            break
        }
        'amaru;snapshot;help;create' {
            break
        }
        'amaru;snapshot;help;publish' {
            break
        }
        'amaru;snapshot;help;reindex' {
            break
        }
        'amaru;snapshot;help;help' {
            break
        }
        'amaru;mithril' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('sync', 'sync', [CompletionResultType]::ParameterValue, 'Download blocks from Mithril and synchronize the chain and ledger stores')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;mithril;sync' {
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--snapshots', '--snapshots', [CompletionResultType]::ParameterName, 'Path of the Mithril snapshots on-disk storage.')
            [CompletionResult]::new('--until-slot', '--until-slot', [CompletionResultType]::ParameterName, 'Ingest blocks until (and including) the given slot. If not provided, will ingest all available blocks')
            [CompletionResult]::new('--max-blocks', '--max-blocks', [CompletionResultType]::ParameterName, 'Ingest at most the given number of blocks. If not provided, will ingest all available blocks')
            [CompletionResult]::new('--log-export', '--log-export', [CompletionResultType]::ParameterName, 'Also write traces to a file. Repeat for one file per occurrence')
            [CompletionResult]::new('--log-otlp', '--log-otlp', [CompletionResultType]::ParameterName, 'Export OpenTelemetry signals via OTLP; without a value, export all signals')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--log-json', '--log-json', [CompletionResultType]::ParameterName, 'Emit trace events as structured JSON instead of human-readable text')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;mithril;help' {
            [CompletionResult]::new('sync', 'sync', [CompletionResultType]::ParameterValue, 'Download blocks from Mithril and synchronize the chain and ledger stores')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;mithril;help;sync' {
            break
        }
        'amaru;mithril;help;help' {
            break
        }
        'amaru;dev' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('env', 'env', [CompletionResultType]::ParameterValue, 'Environment configuration tools')
            [CompletionResult]::new('chain', 'chain', [CompletionResultType]::ParameterValue, 'Chain store operations')
            [CompletionResult]::new('software-tag', 'software-tag', [CompletionResultType]::ParameterValue, 'CIP-0203 block producer tag operations')
            [CompletionResult]::new('traces', 'traces', [CompletionResultType]::ParameterValue, 'Observability and trace operations')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;env' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('generate', 'generate', [CompletionResultType]::ParameterValue, 'Generate an environment file from the node command-line interface')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;env;generate' {
            [CompletionResult]::new('--override', '--override', [CompletionResultType]::ParameterName, 'Override the default value of an environment variable')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--json', '--json', [CompletionResultType]::ParameterName, 'Generate a JSON object instead of .env textual config')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;env;help' {
            [CompletionResult]::new('generate', 'generate', [CompletionResultType]::ParameterValue, 'Generate an environment file from the node command-line interface')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;env;help;generate' {
            break
        }
        'amaru;dev;env;help;help' {
            break
        }
        'amaru;dev;chain' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('ancestors', 'ancestors', [CompletionResultType]::ParameterValue, 'Walk back from a given point showing block height, presence, validation status and best chain flag')
            [CompletionResult]::new('best-chain', 'best-chain', [CompletionResultType]::ParameterValue, 'Show the best chain tip and computed best tip candidate')
            [CompletionResult]::new('children', 'children', [CompletionResultType]::ParameterValue, 'Walk forward from a given point showing child tips with validation status')
            [CompletionResult]::new('clear-invalid', 'clear-invalid', [CompletionResultType]::ParameterValue, 'Clear the validation status of the given blocks from the chain database')
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump the content of the chain database for troubleshooting purposes')
            [CompletionResult]::new('fetch', 'fetch', [CompletionResultType]::ParameterValue, 'Fetch specified chain headers')
            [CompletionResult]::new('migrate', 'migrate', [CompletionResultType]::ParameterValue, 'Migrate the chain database to the current version')
            [CompletionResult]::new('prune', 'prune', [CompletionResultType]::ParameterValue, 'Prune old chain data going backward, limited by available ledger states')
            [CompletionResult]::new('remove', 'remove', [CompletionResultType]::ParameterValue, 'Remove the given chain fragment from the chain database')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;chain;ancestors' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;chain;best-chain' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;chain;children' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;chain;clear-invalid' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;chain;dump' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--ancestors', '--ancestors', [CompletionResultType]::ParameterName, 'ancestors')
            [CompletionResult]::new('--children', '--children', [CompletionResultType]::ParameterName, 'children')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--headers', '--headers', [CompletionResultType]::ParameterName, 'headers')
            [CompletionResult]::new('--parents-children', '--parents-children', [CompletionResultType]::ParameterName, 'parents-children')
            [CompletionResult]::new('--nonces', '--nonces', [CompletionResultType]::ParameterName, 'nonces')
            [CompletionResult]::new('--opcert-sequence-numbers', '--opcert-sequence-numbers', [CompletionResultType]::ParameterName, 'opcert-sequence-numbers')
            [CompletionResult]::new('--blocks', '--blocks', [CompletionResultType]::ParameterName, 'blocks')
            [CompletionResult]::new('--best-chain', '--best-chain', [CompletionResultType]::ParameterName, 'best-chain')
            [CompletionResult]::new('--find-best-candidate', '--find-best-candidate', [CompletionResultType]::ParameterName, 'find-best-candidate')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;dev;chain;fetch' {
            [CompletionResult]::new('--headers', '--headers', [CompletionResultType]::ParameterName, 'Path where to store fetched headers')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--parent', '--parent', [CompletionResultType]::ParameterName, 'Parent point of the header to fetch')
            [CompletionResult]::new('--peer', '--peer', [CompletionResultType]::ParameterName, 'Address of the node to connect to for retrieving chain data')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;dev;chain;migrate' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;dev;chain;prune' {
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--db-ledger', '--db-ledger', [CompletionResultType]::ParameterName, 'Path to the ledger on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;chain;remove' {
            [CompletionResult]::new('--from-point', '--from-point', [CompletionResultType]::ParameterName, 'The point from which onward to remove the chain')
            [CompletionResult]::new('--db-chain', '--db-chain', [CompletionResultType]::ParameterName, 'Path to the chain on-disk storage')
            [CompletionResult]::new('--network', '--network', [CompletionResultType]::ParameterName, 'Target Cardano network')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--only-blocks', '--only-blocks', [CompletionResultType]::ParameterName, 'Remove only blocks')
            [CompletionResult]::new('--only-validation-results', '--only-validation-results', [CompletionResultType]::ParameterName, 'Remove only validation results')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;dev;chain;help' {
            [CompletionResult]::new('ancestors', 'ancestors', [CompletionResultType]::ParameterValue, 'Walk back from a given point showing block height, presence, validation status and best chain flag')
            [CompletionResult]::new('best-chain', 'best-chain', [CompletionResultType]::ParameterValue, 'Show the best chain tip and computed best tip candidate')
            [CompletionResult]::new('children', 'children', [CompletionResultType]::ParameterValue, 'Walk forward from a given point showing child tips with validation status')
            [CompletionResult]::new('clear-invalid', 'clear-invalid', [CompletionResultType]::ParameterValue, 'Clear the validation status of the given blocks from the chain database')
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump the content of the chain database for troubleshooting purposes')
            [CompletionResult]::new('fetch', 'fetch', [CompletionResultType]::ParameterValue, 'Fetch specified chain headers')
            [CompletionResult]::new('migrate', 'migrate', [CompletionResultType]::ParameterValue, 'Migrate the chain database to the current version')
            [CompletionResult]::new('prune', 'prune', [CompletionResultType]::ParameterValue, 'Prune old chain data going backward, limited by available ledger states')
            [CompletionResult]::new('remove', 'remove', [CompletionResultType]::ParameterValue, 'Remove the given chain fragment from the chain database')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;chain;help;ancestors' {
            break
        }
        'amaru;dev;chain;help;best-chain' {
            break
        }
        'amaru;dev;chain;help;children' {
            break
        }
        'amaru;dev;chain;help;clear-invalid' {
            break
        }
        'amaru;dev;chain;help;dump' {
            break
        }
        'amaru;dev;chain;help;fetch' {
            break
        }
        'amaru;dev;chain;help;migrate' {
            break
        }
        'amaru;dev;chain;help;prune' {
            break
        }
        'amaru;dev;chain;help;remove' {
            break
        }
        'amaru;dev;chain;help;help' {
            break
        }
        'amaru;dev;software-tag' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('decode', 'decode', [CompletionResultType]::ParameterValue, 'Decode the CIP-0203 block producer tag carried in a header''s protocol version')
            [CompletionResult]::new('current', 'current', [CompletionResultType]::ParameterValue, 'Print the tag this binary writes into the headers it forges')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;software-tag;decode' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;software-tag;current' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;software-tag;help' {
            [CompletionResult]::new('decode', 'decode', [CompletionResultType]::ParameterValue, 'Decode the CIP-0203 block producer tag carried in a header''s protocol version')
            [CompletionResult]::new('current', 'current', [CompletionResultType]::ParameterValue, 'Print the tag this binary writes into the headers it forges')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;software-tag;help;decode' {
            break
        }
        'amaru;dev;software-tag;help;current' {
            break
        }
        'amaru;dev;software-tag;help;help' {
            break
        }
        'amaru;dev;traces' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump all registered trace schemas as JSON Schema')
            [CompletionResult]::new('schema', 'schema', [CompletionResultType]::ParameterValue, 'Get the traces JSON schema (alias for dump)')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;traces;dump' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--compact', '--compact', [CompletionResultType]::ParameterName, 'Compact JSON output (no pretty-printing)')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help (see more with ''--help'')')
            break
        }
        'amaru;dev;traces;schema' {
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--compact', '--compact', [CompletionResultType]::ParameterName, 'Compact JSON output (no pretty-printing)')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;dev;traces;help' {
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump all registered trace schemas as JSON Schema')
            [CompletionResult]::new('schema', 'schema', [CompletionResultType]::ParameterValue, 'Get the traces JSON schema (alias for dump)')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;traces;help;dump' {
            break
        }
        'amaru;dev;traces;help;schema' {
            break
        }
        'amaru;dev;traces;help;help' {
            break
        }
        'amaru;dev;help' {
            [CompletionResult]::new('env', 'env', [CompletionResultType]::ParameterValue, 'Environment configuration tools')
            [CompletionResult]::new('chain', 'chain', [CompletionResultType]::ParameterValue, 'Chain store operations')
            [CompletionResult]::new('software-tag', 'software-tag', [CompletionResultType]::ParameterValue, 'CIP-0203 block producer tag operations')
            [CompletionResult]::new('traces', 'traces', [CompletionResultType]::ParameterValue, 'Observability and trace operations')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;dev;help;env' {
            [CompletionResult]::new('generate', 'generate', [CompletionResultType]::ParameterValue, 'Generate an environment file from the node command-line interface')
            break
        }
        'amaru;dev;help;env;generate' {
            break
        }
        'amaru;dev;help;chain' {
            [CompletionResult]::new('ancestors', 'ancestors', [CompletionResultType]::ParameterValue, 'Walk back from a given point showing block height, presence, validation status and best chain flag')
            [CompletionResult]::new('best-chain', 'best-chain', [CompletionResultType]::ParameterValue, 'Show the best chain tip and computed best tip candidate')
            [CompletionResult]::new('children', 'children', [CompletionResultType]::ParameterValue, 'Walk forward from a given point showing child tips with validation status')
            [CompletionResult]::new('clear-invalid', 'clear-invalid', [CompletionResultType]::ParameterValue, 'Clear the validation status of the given blocks from the chain database')
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump the content of the chain database for troubleshooting purposes')
            [CompletionResult]::new('fetch', 'fetch', [CompletionResultType]::ParameterValue, 'Fetch specified chain headers')
            [CompletionResult]::new('migrate', 'migrate', [CompletionResultType]::ParameterValue, 'Migrate the chain database to the current version')
            [CompletionResult]::new('prune', 'prune', [CompletionResultType]::ParameterValue, 'Prune old chain data going backward, limited by available ledger states')
            [CompletionResult]::new('remove', 'remove', [CompletionResultType]::ParameterValue, 'Remove the given chain fragment from the chain database')
            break
        }
        'amaru;dev;help;chain;ancestors' {
            break
        }
        'amaru;dev;help;chain;best-chain' {
            break
        }
        'amaru;dev;help;chain;children' {
            break
        }
        'amaru;dev;help;chain;clear-invalid' {
            break
        }
        'amaru;dev;help;chain;dump' {
            break
        }
        'amaru;dev;help;chain;fetch' {
            break
        }
        'amaru;dev;help;chain;migrate' {
            break
        }
        'amaru;dev;help;chain;prune' {
            break
        }
        'amaru;dev;help;chain;remove' {
            break
        }
        'amaru;dev;help;software-tag' {
            [CompletionResult]::new('decode', 'decode', [CompletionResultType]::ParameterValue, 'Decode the CIP-0203 block producer tag carried in a header''s protocol version')
            [CompletionResult]::new('current', 'current', [CompletionResultType]::ParameterValue, 'Print the tag this binary writes into the headers it forges')
            break
        }
        'amaru;dev;help;software-tag;decode' {
            break
        }
        'amaru;dev;help;software-tag;current' {
            break
        }
        'amaru;dev;help;traces' {
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump all registered trace schemas as JSON Schema')
            [CompletionResult]::new('schema', 'schema', [CompletionResultType]::ParameterValue, 'Get the traces JSON schema (alias for dump)')
            break
        }
        'amaru;dev;help;traces;dump' {
            break
        }
        'amaru;dev;help;traces;schema' {
            break
        }
        'amaru;dev;help;help' {
            break
        }
        'amaru;shell-completions' {
            [CompletionResult]::new('--output-dir', '--output-dir', [CompletionResultType]::ParameterName, 'output-dir')
            [CompletionResult]::new('--log-output', '--log-output', [CompletionResultType]::ParameterName, 'log-output')
            [CompletionResult]::new('--with-open-telemetry', '--with-open-telemetry', [CompletionResultType]::ParameterName, 'with-open-telemetry')
            [CompletionResult]::new('--with-json-traces', '--with-json-traces', [CompletionResultType]::ParameterName, 'with-json-traces')
            [CompletionResult]::new('-h', '-h', [CompletionResultType]::ParameterName, 'Print help')
            [CompletionResult]::new('--help', '--help', [CompletionResultType]::ParameterName, 'Print help')
            break
        }
        'amaru;help' {
            [CompletionResult]::new('node', 'node', [CompletionResultType]::ParameterValue, 'Manage and operate the Amaru node')
            [CompletionResult]::new('pool', 'pool', [CompletionResultType]::ParameterValue, 'Stake pool operator tools')
            [CompletionResult]::new('transaction', 'transaction', [CompletionResultType]::ParameterValue, 'Offline transaction tools')
            [CompletionResult]::new('peer', 'peer', [CompletionResultType]::ParameterValue, 'Probe remote peers (handshake, tip, peer-share)')
            [CompletionResult]::new('snapshot', 'snapshot', [CompletionResultType]::ParameterValue, 'Manage bootstrap snapshots')
            [CompletionResult]::new('mithril', 'mithril', [CompletionResultType]::ParameterValue, 'Synchronize Amaru using Mithril snapshots')
            [CompletionResult]::new('dev', 'dev', [CompletionResultType]::ParameterValue, 'Developer and debugging tools')
            [CompletionResult]::new('shell-completions', 'shell-completions', [CompletionResultType]::ParameterValue, 'shell-completions')
            [CompletionResult]::new('help', 'help', [CompletionResultType]::ParameterValue, 'Print this message or the help of the given subcommand(s)')
            break
        }
        'amaru;help;node' {
            [CompletionResult]::new('run', 'run', [CompletionResultType]::ParameterValue, 'Run the node in all its glory')
            [CompletionResult]::new('bootstrap', 'bootstrap', [CompletionResultType]::ParameterValue, 'Bootstrap the node with needed data.')
            [CompletionResult]::new('rollback', 'rollback', [CompletionResultType]::ParameterValue, 'Roll the node databases back after a failure (for example a wrongly invalidated block)')
            [CompletionResult]::new('rm', 'rm', [CompletionResultType]::ParameterValue, 'Remove the node''s ledger and chain databases')
            break
        }
        'amaru;help;node;run' {
            break
        }
        'amaru;help;node;bootstrap' {
            break
        }
        'amaru;help;node;rollback' {
            break
        }
        'amaru;help;node;rm' {
            break
        }
        'amaru;help;pool' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate pool cold keys and optional payment and owner/reward stake keys offline')
            [CompletionResult]::new('cert', 'cert', [CompletionResultType]::ParameterValue, 'Manage operational certificates')
            [CompletionResult]::new('cold', 'cold', [CompletionResultType]::ParameterValue, 'Manage pool cold keys and certificate issue counters offline')
            [CompletionResult]::new('kes', 'kes', [CompletionResultType]::ParameterValue, 'Manage hot KES signing keys')
            [CompletionResult]::new('id', 'id', [CompletionResultType]::ParameterValue, 'Manage the stake pool ID')
            [CompletionResult]::new('schedule', 'schedule', [CompletionResultType]::ParameterValue, 'Inspect stake pool schedules')
            [CompletionResult]::new('vrf', 'vrf', [CompletionResultType]::ParameterValue, 'Manage VRF keys')
            break
        }
        'amaru;help;pool;create' {
            break
        }
        'amaru;help;pool;cert' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create an operational certificate offline and advance its cold key''s issue counter')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Inspect an operational certificate and display its fields')
            break
        }
        'amaru;help;pool;cert;create' {
            break
        }
        'amaru;help;pool;cert;inspect' {
            break
        }
        'amaru;help;pool;cold' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate raw cold keys and a binary CBOR issue counter starting at zero')
            break
        }
        'amaru;help;pool;cold;create' {
            break
        }
        'amaru;help;pool;kes' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a KES key pair')
            [CompletionResult]::new('period', 'period', [CompletionResultType]::ParameterValue, 'Show the current KES period and how many periods remain before key rotation is required')
            break
        }
        'amaru;help;pool;kes;create' {
            break
        }
        'amaru;help;pool;kes;period' {
            break
        }
        'amaru;help;pool;id' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Derive the pool ID from a cold verification key')
            break
        }
        'amaru;help;pool;id;inspect' {
            break
        }
        'amaru;help;pool;schedule' {
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Export the slots led by a pool in one epoch. By default, this can only go back up to the available ledger snapshots. Run amaru with a higher `--ledger-max-extra-snapshots` if you need access to earlier schedules')
            break
        }
        'amaru;help;pool;schedule;inspect' {
            break
        }
        'amaru;help;pool;vrf' {
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Generate a VRF key pair')
            [CompletionResult]::new('inspect', 'inspect', [CompletionResultType]::ParameterValue, 'Print the Blake2b-256 hash of a VRF verification key')
            break
        }
        'amaru;help;pool;vrf;create' {
            break
        }
        'amaru;help;pool;vrf;inspect' {
            break
        }
        'amaru;help;transaction' {
            [CompletionResult]::new('sign', 'sign', [CompletionResultType]::ParameterValue, 'Sign a Conway transaction offline, preserving its body and existing witnesses')
            break
        }
        'amaru;help;transaction;sign' {
            break
        }
        'amaru;help;peer' {
            [CompletionResult]::new('probe', 'probe', [CompletionResultType]::ParameterValue, 'Probe one or more remote nodes over node-to-node (handshake, tip, peer-share, keep-alive ping)')
            break
        }
        'amaru;help;peer;probe' {
            break
        }
        'amaru;help;snapshot' {
            [CompletionResult]::new('epochs', 'epochs', [CompletionResultType]::ParameterValue, 'List available bootstrap starting epochs, one per line in ascending order')
            [CompletionResult]::new('create', 'create', [CompletionResultType]::ParameterValue, 'Create the three consecutive epoch snapshots needed for bootstrap')
            [CompletionResult]::new('publish', 'publish', [CompletionResultType]::ParameterValue, 'Upload bootstrap snapshots to S3 and update the network index')
            [CompletionResult]::new('reindex', 'reindex', [CompletionResultType]::ParameterValue, 'Rebuild the snapshot index from archives stored in S3')
            break
        }
        'amaru;help;snapshot;epochs' {
            break
        }
        'amaru;help;snapshot;create' {
            break
        }
        'amaru;help;snapshot;publish' {
            break
        }
        'amaru;help;snapshot;reindex' {
            break
        }
        'amaru;help;mithril' {
            [CompletionResult]::new('sync', 'sync', [CompletionResultType]::ParameterValue, 'Download blocks from Mithril and synchronize the chain and ledger stores')
            break
        }
        'amaru;help;mithril;sync' {
            break
        }
        'amaru;help;dev' {
            [CompletionResult]::new('env', 'env', [CompletionResultType]::ParameterValue, 'Environment configuration tools')
            [CompletionResult]::new('chain', 'chain', [CompletionResultType]::ParameterValue, 'Chain store operations')
            [CompletionResult]::new('software-tag', 'software-tag', [CompletionResultType]::ParameterValue, 'CIP-0203 block producer tag operations')
            [CompletionResult]::new('traces', 'traces', [CompletionResultType]::ParameterValue, 'Observability and trace operations')
            break
        }
        'amaru;help;dev;env' {
            [CompletionResult]::new('generate', 'generate', [CompletionResultType]::ParameterValue, 'Generate an environment file from the node command-line interface')
            break
        }
        'amaru;help;dev;env;generate' {
            break
        }
        'amaru;help;dev;chain' {
            [CompletionResult]::new('ancestors', 'ancestors', [CompletionResultType]::ParameterValue, 'Walk back from a given point showing block height, presence, validation status and best chain flag')
            [CompletionResult]::new('best-chain', 'best-chain', [CompletionResultType]::ParameterValue, 'Show the best chain tip and computed best tip candidate')
            [CompletionResult]::new('children', 'children', [CompletionResultType]::ParameterValue, 'Walk forward from a given point showing child tips with validation status')
            [CompletionResult]::new('clear-invalid', 'clear-invalid', [CompletionResultType]::ParameterValue, 'Clear the validation status of the given blocks from the chain database')
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump the content of the chain database for troubleshooting purposes')
            [CompletionResult]::new('fetch', 'fetch', [CompletionResultType]::ParameterValue, 'Fetch specified chain headers')
            [CompletionResult]::new('migrate', 'migrate', [CompletionResultType]::ParameterValue, 'Migrate the chain database to the current version')
            [CompletionResult]::new('prune', 'prune', [CompletionResultType]::ParameterValue, 'Prune old chain data going backward, limited by available ledger states')
            [CompletionResult]::new('remove', 'remove', [CompletionResultType]::ParameterValue, 'Remove the given chain fragment from the chain database')
            break
        }
        'amaru;help;dev;chain;ancestors' {
            break
        }
        'amaru;help;dev;chain;best-chain' {
            break
        }
        'amaru;help;dev;chain;children' {
            break
        }
        'amaru;help;dev;chain;clear-invalid' {
            break
        }
        'amaru;help;dev;chain;dump' {
            break
        }
        'amaru;help;dev;chain;fetch' {
            break
        }
        'amaru;help;dev;chain;migrate' {
            break
        }
        'amaru;help;dev;chain;prune' {
            break
        }
        'amaru;help;dev;chain;remove' {
            break
        }
        'amaru;help;dev;software-tag' {
            [CompletionResult]::new('decode', 'decode', [CompletionResultType]::ParameterValue, 'Decode the CIP-0203 block producer tag carried in a header''s protocol version')
            [CompletionResult]::new('current', 'current', [CompletionResultType]::ParameterValue, 'Print the tag this binary writes into the headers it forges')
            break
        }
        'amaru;help;dev;software-tag;decode' {
            break
        }
        'amaru;help;dev;software-tag;current' {
            break
        }
        'amaru;help;dev;traces' {
            [CompletionResult]::new('dump', 'dump', [CompletionResultType]::ParameterValue, 'Dump all registered trace schemas as JSON Schema')
            [CompletionResult]::new('schema', 'schema', [CompletionResultType]::ParameterValue, 'Get the traces JSON schema (alias for dump)')
            break
        }
        'amaru;help;dev;traces;dump' {
            break
        }
        'amaru;help;dev;traces;schema' {
            break
        }
        'amaru;help;shell-completions' {
            break
        }
        'amaru;help;help' {
            break
        }
    })

    $completions.Where{ $_.CompletionText -like "$wordToComplete*" } |
        Sort-Object -Property ListItemText
}
