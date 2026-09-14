# Erebine.ai

<div style="text-align: center;">
<img src="https://erebine.ai/erebine-ogimage.png" alt="Project Logo" width="50%">
</div>

A high-performance, accelerated intelligence platform.

Erebine is an OpenAI-compatible inference platform that runs on your own
hardware. A router fronts the API; agents enroll against it with a join
key and serve models from wherever the compute lives -- datacenter GPUs,
CPU fleets, or the Mac on your desk. The standard libraries and tools
that speak the OpenAI API speak to Erebine unchanged.

## Get started

- Run an inference agent in a container:
  [container-agents](https://github.com/Erebine/container-agents)
- Download prebuilt binaries for Linux and macOS:
  [binaries](https://github.com/Erebine/binaries)
- Install with Homebrew: `brew install erebine/tap/erebinectl`
- Install with dnf or apt: [rpm](https://github.com/Erebine/rpm),
  [deb](https://github.com/Erebine/deb)

## Repositories

| Repository | What it is |
| --- | --- |
| [binaries](https://github.com/erebine/binaries) | Prebuilt binaries served through GitHub Releases |
| [container-agents](https://github.com/erebine/container-agents) | Container images and compose files for the agents |
| [homebrew-tap](https://github.com/erebine/homebrew-tap) | Homebrew tap for the Erebine binaries |
| [rpm](https://github.com/erebine/rpm) | RPM packaging |
| [deb](https://github.com/erebine/deb) | Debian/Ubuntu packaging |

## Links

- Site: [erebine.ai](https://erebine.ai)
- Docs: [erebine.ai/docs](https://erebine.ai/docs)
- Contact: hello@erebine.ai

## License

Erebine is MIT-licensed agents, an open API, a proprietary control plane.
The erectl client and the EIM and EEM agents are distributed as MIT-licensed
binaries. The Erebine platform (router, control plane, frontend) is proprietary.
Documentation and design papers are published under CC BY 4.0.

- Licensing details: https://erebine.ai/docs/license
- Trademark policy: https://erebine.ai/trademark
