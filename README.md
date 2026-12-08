# Laravel Rust service for Kubernetes on Wodby

Run [Laravel Rust](https://laravel.com/rust/docs) applications on Kubernetes with Wodby.

This repository defines the Wodby service manifest for a Laravel Rust application built from your Git repository.
The build compiles the frontend assets and the application binary on top of the
[`wodby/rust`](https://github.com/wodby/rust) image.

- [Browse Wodby services](https://wodby.com/services)
- [Wodby service documentation](https://wodby.com/docs/2.0/services/)
- [Service manifest reference](https://wodby.com/docs/2.0/services/template/)

## Service overview

| Property | Manifest configuration |
| --- | --- |
| Service name | `laravel-rust` |
| Based on | [`rust`](https://github.com/wodby/service-rust): versions, endpoint, links and resources |
| Versions | Rust `1` (the latest stable Rust) |
| Type | Application service |
| Image | Built from your repository on top of [`wodby/rust`](https://github.com/wodby/rust) |
| Application build | `npm run build` and the release binary; start from the [Laravel Rust boilerplate](https://github.com/wodby/laravel-rust-boilerplate) |
| Derived services | Queue (`queue:work`) and Scheduler (`schedule:work`) |
| Operations | Runs `migrate --force` before each new version rolls out |

For Laravel in PHP, use the [Laravel PHP service](https://github.com/wodby/service-laravel-php).

## Use this service

Reference `laravel-rust` from a Wodby stack, such as the
[Laravel Rust stack](https://github.com/wodby/stack-laravel-rust). A service is a reusable component and does not
deploy by itself. The stack defines its links, settings, versions, resources, and relationship to the rest of the
application.

## Maintain a custom version

1. Fork this repository.
2. Edit the service manifest and referenced files.
3. Import the repository as a [Git-backed service](https://wodby.com/docs/2.0/services/create/#create-a-git-backed-service).
4. Reference the service from a stack manifest.

Validate the manifest with:

```bash
wodby service validate-manifest service.yml --org <org-id>
```

See the [service manifest reference](https://wodby.com/docs/2.0/services/template/) and the [managed services index](https://github.com/wodby/services).
