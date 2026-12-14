# Virtuaalikoneet TestLabille

![VM](./docs/img/testlab-vm-images.webp)

Valmiit Fedora-virtuaalikoneet TestLabille. Jokainen levykuva on puhdas, minimaalinen Fedora-asennus, samanlainen kuin pilvipalvelujen tarjoamat tavalliset levykuvat, joten jokainen testi alkaa samasta tyhjästä koneesta.

## Mitä levykuvassa on

- Fedora 45:n minimaalinen asennus
- cloud-init, joka luo käyttäjän ensimmäisellä käynnistyksellä
- QEMU guest agent, vim ja htop
- Ei mitään muuta: ei podmania, Cockpitia eikä palomuuria, ja root-kirjautuminen on lukittu

## Mistä levykuvat saa

Levykuvat ovat quay.io:ssa osoitteessa `quay.io/vellamo/testlab-vm`:

- `fedora-45-aarch64` Maceille (Lima)
- `fedora-45-x86_64` Linuxille (QEMU/KVM)

Tämän sivun loppuosaa tarvitset vain, jos rakennat levykuvat itse.

## Mitä tarvitset

- QEMU ja sen UEFI-laiteohjelmisto: `brew install qemu` Macilla, `sudo dnf install qemu-system-x86 qemu-img edk2-ovmf` x86_64-Fedorassa, `sudo dnf install qemu-system-aarch64 qemu-img edk2-aarch64` aarch64-Fedorassa
- podman 5.7 tai uudempi, vain työntämistä varten. Macilla image-push käynnistää podman-koneen, jos se on pysähtynyt. Jos sinulla ei vielä ole konetta, luo se komennolla `podman machine init`.

## Valmistele uusi kopio

Tekee komennoista suoritettavia, rajaa tiedoston `.env` vain omaan käyttöösi, jos se on olemassa, ja tarkistaa, että koneella on kaikki rakentamiseen ja työntämiseen tarvittava.

```bash
bash src/app/lib/cli/cmd.prepare-project.sh
```

## Rakenna levykuva

Asentaa Fedoran automaattisesti ja tallentaa levykuvan kansioon `artifacts/images/`. Levykuva rakennetaan sen koneen suoritintyypille, jolla komentoa ajetaan.

```bash
./image-build
```

## Työnnä levykuva quay.io:hon

Kopioi ensin, vain kerran, asetustiedosto. Avaa sitten `.env` ja täytä quay.io-robottitilisi kenttään `QUAY_USERNAME` ja sen token kenttään `QUAY_TOKEN`. Git ohittaa tiedoston `.env`, joten tokenisi pysyy omalla koneellasi.

```bash
cp .env.example .env
```

Rajaa tiedosto vain omaan käyttöösi:

```bash
chmod 600 .env
```

Työnnä sitten. Tämä korvaa quay.io:ssa nyt olevan levykuvan.

```bash
./image-push
```

## Tarkista julkaistut levykuvat

Tarkistaa, että nykyisen Fedora-version molemmat levykuvat ovat quay.io:ssa ja että ne on työnnetty viimeisen 7 päivän aikana. Kirjautumista ei tarvita.

```bash
./image-check
```

## Siivoa

Poistaa kaiken, mitä image-build ja image-push jättivät kansioon `artifacts/`. Tiedostoon `.env` ei kosketa.

```bash
./clean-artifacts
```

## Lisää ohjeita

`bash src/app/lib/cli/cmd.prepare-project.sh --help`, `./image-build --help`, `./image-push --help`, `./image-check --help` ja `./clean-artifacts --help` kertovat kunkin komennon käytöstä. Kaikki, mitä levykuvaan tulee, on määritelty tiedostossa `src/app/lib/kickstarts/fedora-45.ks`.
