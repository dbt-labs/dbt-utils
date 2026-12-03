# Using `dbt_utils` with community-supported adapters

`dbt_utils` is tested in CI on **Postgres, Snowflake, Redshift, and BigQuery** ([`supported_adapters.env`](../supported_adapters.env)). Other adapters are community-supported: some macros may work as-is, and others need an adapter-specific override.

Overrides work through [`adapter.dispatch`](https://docs.getdbt.com/reference/dbt-jinja-functions/dispatch). See [Dispatch macros](../README.md#dispatch-macros) for the basics.

## Three routes to support

| Route | Where the override lives | What the user configures |
|---|---|---|
| **0. Works as-is** | Nowhere: `default__` works, or the adapter implements the `dbt.*` macros that `dbt_utils` builds on | Nothing |
| **1. Shim package** | A separate dbt package, e.g. `tsql_utils` | Add the shim to `search_order` |
| **2. Bundled with the adapter** | Macros shipped inside the adapter, e.g. `dbt-sqlserver` | Add `dbt` to `search_order` |

Overrides can also live in your own project (see [Dispatch macros](../README.md#dispatch-macros)).

Examples (pinned to commits):
- Shim: [`tsql-utils` README](https://github.com/dbt-msft/tsql-utils/blob/0456db8330d37f00239607abf4b01fac464aaca9/README.md)
- Bundled with `dbt-sqlserver`: [README](https://github.com/dbt-msft/dbt-sqlserver/blob/8c4cf1be2199ddf71dc1f4bc0fc2d29d5a17c037/README.md)
- Bundled with `dbt-fabric`: [`dbt-utils` page](https://github.com/sdebruyn/dbt-fabric/blob/288a32bf0828ce9ad28728e71ef82ad88ba39f02/docs/packages/dbt-utils.md)

## For users

1. **Try `dbt_utils` as-is.** Many macros work without an override.
2. **If a macro fails, look for a shim.** Examples listed on the [Package Hub](https://hub.getdbt.com/):
   [athena](https://hub.getdbt.com/lalalilo/athena_utils/latest/),
   [duckdb](https://hub.getdbt.com/sdebruyn/dbt_duckdb_utils/latest/),
   [materialize](https://hub.getdbt.com/MaterializeInc/materialize_dbt_utils/latest/),
   [teradata](https://hub.getdbt.com/Teradata/teradata_utils/latest/),
   [trino](https://hub.getdbt.com/starburstdata/trino_utils/latest/),
   [tsql](https://hub.getdbt.com/dbt-msft/tsql_utils/latest/).
   Also check your adapter's documentation. Coverage varies by package, so read its README for exclusions.
3. **Configure dispatch** in your root project's `dbt_project.yml`. Installing a shim does not activate it.

   ```yaml
   # Route 1: shim package
   dispatch:
     - macro_namespace: dbt_utils
       search_order:
         - my_project        # name in dbt_project.yml
         - my_adapter_utils  # shim package
         - dbt_utils         # default implementations

   # Route 2: overrides bundled with the adapter
   dispatch:
     - macro_namespace: dbt_utils
       search_order:
         - my_project        # name in dbt_project.yml
         - dbt               # overrides bundled with the adapter
         - dbt_utils         # default implementations

   # Routes 1 and 2 combined
   dispatch:
     - macro_namespace: dbt_utils
       search_order:
         - my_project        # name in dbt_project.yml
         - dbt               # overrides bundled with the adapter
         - my_adapter_utils  # shim package
         - dbt_utils         # default implementations
   ```

   `my_project` is the `name:` of your root project. Include it first so your own overrides keep working.
   Search order is by package first, then adapter prefix, so a `default__` macro in an earlier package beats an `<adapter>__` macro in a later one.
4. **No shim, or it's missing a macro?** Write your own `<adapter>__<macro_name>` in your project's `macros/`, or open an issue with the adapter or shim repository. Please don't open one here: `dbt_utils` doesn't maintain these adapters.

## For maintainers

1. **Find what's broken.** Run this repo's [`integration_tests`](../integration_tests) against your adapter (see [`run_test.sh`](../run_test.sh): `dbt deps` then `dbt build --full-refresh`). Failures are the macros that need work.
2. **Fix at the lowest level.** Prefer implementing the missing `dbt.*` macro (e.g. `type_string`, `concat`, `hash`) in your adapter. That fixes many `dbt_utils` macros, and other packages, at once. Add a `<adapter>__<macro_name>` override only when that isn't enough.
3. **Choose where to publish it.** A shim has its own release cadence and owner. Bundling ties fixes to adapter releases. Contributing to `dbt_utils` is possible for small, broadly useful changes with a testing owner, but not required.
4. **Overrides can only replace macros that dispatch.** Look for `adapter.dispatch('name', 'dbt_utils')` in the macro's source. If it's missing, open an issue or PR here.
5. **Test through the public API.** Call `dbt_utils.<macro>` with the same `dispatch` config users will have. Calling `<adapter>__<macro>` directly doesn't prove it gets selected. Check results, not just compilation.
6. **Document it.** In your README, state the tested `dbt_utils` range, the exact `dispatch` config, and any macros that aren't supported.
