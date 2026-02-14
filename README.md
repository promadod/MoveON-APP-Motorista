#  MoveON - Aplicativo do Motorista

![Versão](https://img.shields.io/badge/versão-1.0.0-blue.svg)
![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)
![Status](https://img.shields.io/badge/Status-Beta_Testing-success)

O **MoveON** é um aplicativo SaaS de mobilidade urbana projetado para dar total autonomia aos motoristas particulares. Em vez de depender de grandes plataformas e pagar taxas abusivas, o motorista tem seu próprio sistema de recebimento de corridas, agendamentos e controle financeiro.


##  Screenshots do App

<p align="center">
  <img src="screenshots/login.jpeg" width="30%" alt="Tela de Login">
  &nbsp; &nbsp;
  <img src="screenshots/agendados.PNG" width="30%" alt="Painel de Corridas Agendadas">
  &nbsp; &nbsp;
  <img src="screenshots/em-rota.PNG" width="30%" alt="Painel de Corridas Para Rotas">
</p>

##  Funcionalidades Principais (Versão 1.0)

###  Navegação e Mapas Avançados

* **Busca Híbrida Inteligente:** Utiliza as APIs **Photon (Komoot)** e **Nominatim (OpenStreetMap)** para encontrar desde endereços exatos até estabelecimentos comerciais (Supermercados, Shoppings, etc).

* **Roteirização OSRM:** Cálculo de rota preciso traçando a distância em KM entre a origem e o destino.

* **Integração Externa:** Abertura direta da rota nos aplicativos **Waze** ou **Google Maps** com apenas um clique.

###  Gestão de Corridas (Painel)


* **Status em Tempo Real:** Separação de corridas em abas intuitivas: *Novas, Agendados e Em Rota*.

* **Agendamentos:** Motoristas podem receber corridas agendadas (identificadas com tarja preta exclusiva) e aceitar ou rejeitá-las.

* **Comunicação Direta:** Botão para abrir o WhatsApp do cliente diretamente pelo histórico de corridas.

###  Autonomia do Motorista

* **Precificação Dinâmica:** O próprio motorista configura o **Valor por KM** e a **Taxa de Deslocamento** fixa. O app calcula a estimativa de preço automaticamente.

* **Controle de Jornada:** Tela dedicada para configurar **Horários de Atendimento**.

* **Modo de Trabalho:** O motorista pode ligar/desligar a opção de receber corridas "Para Agora" (Imediatas), aceitando apenas agendamentos se preferir.

###  Financeiro e Pagamentos

* **Pagamento Descomplicado:** Recebimento direto na conta do motorista.

* **Integração PIX:** Geração de **QR Code PIX dinâmico** diretamente na tela de finalização de corrida, puxando a chave configurada pelo motorista.

* **Dashboard de Ganhos:** Relatórios de faturamento filtrados por *Hoje, Semana e Mês*, mostrando total arrecadado e número de corridas.

###  Design e UI/UX

* **Glassmorphism:** Telas de Login e Cadastro modernas com efeito de vidro fosco (Blur).

* **Identidade Visual:** Paleta de cores premium (Preto Tech e Verde Ação) pensada para uso contínuo sem cansar a vista (Dark/Light balanceado).

##  Tecnologias Utilizadas

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **Requisições HTTP:** [Dio](https://pub.dev/packages/dio) & [HTTP](https://pub.dev/packages/http)
* **Mapas:** [Flutter Map](https://pub.dev/packages/flutter_map) + OpenStreetMap
* **Geolocalização:** [Geolocator](https://pub.dev/packages/geolocator)
* **Geração PIX:** [QR Flutter](https://pub.dev/packages/qr_flutter)
* **Armazenamento Local:** [Shared Preferences](https://pub.dev/packages/shared_preferences)

##  Como Testar o App (Beta Testers)

1. Faça o download do arquivo `app-release.apk` disponibilizado pela administração.
2. No seu celular Android, vá a **Configurações > Segurança** e habilite a instalação de **Fontes Desconhecidas**.
3. Clique no arquivo baixado e selecione **Instalar**.
4. Crie sua conta informando seus dados e configure sua chave PIX no menu principal antes de iniciar as corridas!

##  Próximos Passos (Roadmap v2.0)

* [ ] **Ecossistema MoveON:** Recebimento de rotas de entrega integradas ao sistema de PDV (Lojas parceiras).
* [ ] **Aba "Entregas":** Painel dedicado para logística com listagem de itens do pacote e valor da mercadoria.


*Desenvolvido por Preapdev - 2026*
