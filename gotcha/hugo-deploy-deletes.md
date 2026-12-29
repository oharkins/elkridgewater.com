# hugo deploy deletes extra keys

`[deployment] maxDeletes = -1` lets `hugo deploy` remove bucket objects that are not in `public/`.

The extensionless stubs are not in `public/`, so a deploy deletes `services` and `contact` unless the workflow uploads them again afterward. The stub upload step has to stay after `hugo deploy`.

The same setting means the production bucket should hold this site only. Do not store unrelated files in `s3://elkridgewater.com`.
