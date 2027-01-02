<#
    Fixture tables, fixture texts, and functions of the DocsScannerContract suites (issue #1376), moved from
    DocsScannerContract.Tests.ps1. Dot-source it in BeforeAll: it sets the script variables that the cases
    and the functions read, and runs no analyzer. The caller imports the analyzer modules and
    Docs.ScannerTestSupport.psm1.
#>

$script:Row = @{
    'typescript-cli'     = @{ Leaf = 'DocsAnalyzerTypeScriptCli.psm1'; Function = 'Invoke-DocsAnalyzerTypeScriptCli'; Kinds = @('cli-command', 'cli-option') }
    'typescript-http'    = @{ Leaf = 'DocsAnalyzerTypeScriptHttp.psm1'; Function = 'Invoke-DocsAnalyzerTypeScriptHttp'; Kinds = @('http-route') }
    'typescript-exports' = @{ Leaf = 'DocsAnalyzerTypeScriptExports.psm1'; Function = 'Invoke-DocsAnalyzerTypeScriptExports'; Kinds = @('public-symbol') }
    'dotnet-http'        = @{ Leaf = 'DocsAnalyzerDotnetHttp.psm1'; Function = 'Invoke-DocsAnalyzerDotnetHttp'; Kinds = @('http-route') }
    'dotnet-config'      = @{ Leaf = 'DocsAnalyzerDotnetConfig.psm1'; Function = 'Invoke-DocsAnalyzerDotnetConfig'; Kinds = @('config-key') }
    'dotnet-public-api'  = @{ Leaf = 'DocsAnalyzerDotnetApi.psm1'; Function = 'Invoke-DocsAnalyzerDotnetApi'; Kinds = @('public-symbol') }
    'extension-import'   = @{ Leaf = 'DocsAnalyzerExtensionImport.psm1'; Function = 'Invoke-DocsAnalyzerExtensionImport'; Kinds = @('cli-command', 'cli-option', 'http-route', 'config-key', 'public-symbol', 'architecture-component') }
}
$script:BuiltIn = @('typescript-cli', 'typescript-http', 'typescript-exports', 'dotnet-http', 'dotnet-config', 'dotnet-public-api')
$script:NotPrecision = @('INPUT_OVER_BOUND', 'INPUT_UNDECODABLE', 'TS_LEXICAL_INVALID', 'CSHARP_LEXICAL_INVALID', 'TOKEN_LIMIT', 'JSON_INVALID', 'INPUT_KEY_LIMIT', 'DECLARATION_INVALID', 'DUPLICATE_DECLARATION', 'EXTENSION_FINDING_SKIPPED', 'EXTENSION_REPOSITORY_UNVERIFIED', 'EXTENSION_REVISION_UNVERIFIED', 'EXTENSION_MANIFEST_INVALID', 'EXTENSION_MANIFEST_DIGEST_MISMATCH', 'EXTENSION_REPOSITORY_MISMATCH', 'EXTENSION_ADAPTER_INVALID', 'EXTENSION_INPUT_NOT_CAPTURED', 'EXTENSION_INPUT_DIGEST_MISMATCH', 'EXTENSION_RESULT_DIGEST_MISMATCH', 'EXTENSION_RESULT_INVALID', 'EXTENSION_FINDING_SOURCE_MISMATCH')

function Invoke-TestAnalyzer {
    # Dispatches to the analyzer function by registered identifier (static names only).
    param([string] $Id, [AllowEmptyCollection()] [object[]] $CapturedInput, [AllowNull()] [object] $Selection)
    switch ($Id) {
        'typescript-cli' { Invoke-DocsAnalyzerTypeScriptCli -CapturedInput $CapturedInput -Selection $Selection }
        'typescript-http' { Invoke-DocsAnalyzerTypeScriptHttp -CapturedInput $CapturedInput -Selection $Selection }
        'typescript-exports' { Invoke-DocsAnalyzerTypeScriptExports -CapturedInput $CapturedInput -Selection $Selection }
        'dotnet-http' { Invoke-DocsAnalyzerDotnetHttp -CapturedInput $CapturedInput -Selection $Selection }
        'dotnet-config' { Invoke-DocsAnalyzerDotnetConfig -CapturedInput $CapturedInput -Selection $Selection }
        'dotnet-public-api' { Invoke-DocsAnalyzerDotnetApi -CapturedInput $CapturedInput -Selection $Selection }
        'extension-import' { Invoke-DocsAnalyzerExtensionImport -CapturedInput $CapturedInput -Selection $Selection }
        default { throw "unknown analyzer $Id" }
    }
}

$script:CliMainText = @'
import { program } from 'commander';
import { other } from './other';
program.command('run');
for (const name of names) {
  program.command(name);
}
program.command(`dyn-${x}`);
program.command(...args);
program.addCommand(other);
cli.command('x');
'@
$script:CliYargsText = @'
import yargs from 'yargs';
import { build } from './build';

yargs(process.argv)
  .scriptName('tool')
  .option('verbose', { alias: 'v' })
  .command('serve [port]', 'start')
  .command(build)
  .command(require('./other'))
  .commandDir('cmds')
  .parse();
'@
$script:HttpAppText = @'
import express, { Router } from 'express';
import itemsRouter from './routes/items';

const app = express();
app.get('/', home);
app.use('/items', itemsRouter);
app.use('/missing', unknownRouter);
app.use(dynamicPrefix, itemsRouter);
app.get(computedPath, h);
app.get(/^\/regex/, h);
'@
$script:HttpItemsText = @'
import { Router } from 'express';
const router = Router();
router.get('/:id', getItem);
export default router;
'@
$script:ExportsText = @'
export function plain(a: string): void;
export function plain(a: number): void;
export function plain(a: any) {
  return a;
}
export const { e = 1, ...rest } = obj;
export * from 'some-package';
export = Widget;
declare module 'ambient' {
  export const inside: number;
}
module.exports = plain;
'@
$script:ControllerText = @'
using Microsoft.AspNetCore.Mvc;

namespace Demo.Api
{
    [ApiController]
    [Route("api/[controller]")]
    public class ItemsController : ControllerBase
    {
        [HttpGet]
        public IActionResult List() => Ok();

        [HttpDelete(Constants.DeletePath)]
        public IActionResult Remove() => Ok();
    }

    [Route("[area]/things")]
    public class ThingsController : Controller
    {
        [HttpGet]
        public IActionResult Index() => View();
    }

    public class LegacyController : BaseController
    {
        [HttpGet("legacy")]
        public IActionResult Get() => Ok();
    }
}
'@
$script:MinimalText = @'
var app = builder.Build();
app.MapGet("/", () => "root");
var dyn = app.MapGroup(prefix);
dyn.MapGet("/d", D);
app.MapHub<ChatHub>("/chat");
app.MapControllerRoute(name: "default", pattern: "{controller=Home}/{action=Index}/{id?}");
app.Run();

public static class Extensions
{
    public static IEndpointRouteBuilder MapOrders(this IEndpointRouteBuilder routes)
    {
        routes.MapGet("/orders", ListOrders);
        return routes;
    }
}
'@
$script:HttpConditionalText = "using X;`n#if DEBUG`npublic class AController : ControllerBase { [HttpGet(`"a`")] public IActionResult Get() => Ok(); }`n#else`npublic class AController : ControllerBase { [HttpGet(`"a`")] public IActionResult Get() => Ok(); }`n#endif"
$script:ApiText = @'
namespace Outer
{
    public static class Util
    {
        public static int Twice(int x) => x * 2;
        public broken = 1;
    }
}
'@
$script:ApiConditionalText = "namespace N;`npublic class C`n{`n#if DEBUG`n    public int A;`n#else`n    public int A;`n#endif`n}"
$script:ConfigText = @'
{
  // comment
  "Logging": { "LogLevel": { "Default": "VALUE_x9q" } },
  "Items": [ { "Name": "VALUE2_x9q" } ],
}
'@
$script:ExtensionSelection = @{ repository_id = 'example-repo'; revision = ('a' * 40); registered_analyzer_ids = @('typescript-cli') }

function Get-TestFixture {
    # Returns @{ CapturedInput; Selection } for one analyzer: the fixture set that exercises its precision-limit rows.
    param([string] $Id)
    switch ($Id) {
        'typescript-cli' { return @{ CapturedInput = @((New-DocsTestCapturedInput -Path 'src/cli/main.ts' -Text $script:CliMainText), (New-DocsTestCapturedInput -Path 'bin/tool.ts' -Text $script:CliYargsText)); Selection = $null } }
        'typescript-http' { return @{ CapturedInput = @((New-DocsTestCapturedInput -Path 'src/app.ts' -Text $script:HttpAppText), (New-DocsTestCapturedInput -Path 'src/routes/items.ts' -Text $script:HttpItemsText)); Selection = $null } }
        'typescript-exports' { return @{ CapturedInput = @(New-DocsTestCapturedInput -Path 'src/lib/forms.ts' -Text $script:ExportsText); Selection = @{ source_roots = @('src') } } }
        'dotnet-http' { return @{ CapturedInput = @((New-DocsTestCapturedInput -Path 'src/Controllers.cs' -Text $script:ControllerText), (New-DocsTestCapturedInput -Path 'src/Program.cs' -Text $script:MinimalText), (New-DocsTestCapturedInput -Path 'src/Cond.cs' -Text $script:HttpConditionalText)); Selection = $null } }
        'dotnet-config' { return @{ CapturedInput = @((New-DocsTestCapturedInput -Path 'appsettings.json' -Text $script:ConfigText), (New-DocsTestCapturedInput -Path 'appsettings.Development.json' -Text '{ "Feature": { "Enabled": true } }')); Selection = $null } }
        'dotnet-public-api' { return @{ CapturedInput = @((New-DocsTestCapturedInput -Path 'src/Util.cs' -Text $script:ApiText), (New-DocsTestCapturedInput -Path 'src/Cond.cs' -Text $script:ApiConditionalText)); Selection = $null } }
        'extension-import' {
            $fixture = New-DocsTestExtensionManifest -Finding {
                param($Source)
                @(
                    (New-DocsTestFinding -FindingId 'finding-handle' -Kind 'public-symbol' -RepositoryId 'example-repo' -Revision ('a' * 40) -Path 'src/other/service.rb' -Sha256 $Source['sha256'] -AdapterId 'ruby-adapter' -AdapterVersion '1.2.3' -Symbol 'Service.handle' -LineRange @(2, 2)),
                    (New-DocsTestFinding -FindingId 'finding-thing' -Kind 'ruby-thing' -RepositoryId 'example-repo' -Revision ('a' * 40) -Path 'src/other/service.rb' -Sha256 $Source['sha256'] -AdapterId 'ruby-adapter' -AdapterVersion '1.2.3' -Symbol 'Thing' -LineRange @(1, 1))
                )
            }
            return @{ CapturedInput = @($fixture['CapturedInput']); Selection = $script:ExtensionSelection }
        }
        default { throw "unknown analyzer $Id" }
    }
}

function Get-TestOutputText {
    param([string] $Id, [object[]] $CapturedInput, [AllowNull()] [object] $Selection)
    ConvertTo-DocsTestOutputText -Output (Invoke-TestAnalyzer -Id $Id -CapturedInput $CapturedInput -Selection $Selection)
}
