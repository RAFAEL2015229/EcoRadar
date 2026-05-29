# 🌿 EcoRadar: Conheça, Inspire, Preserve

O **EcoRadar** é uma plataforma móvel desenvolvida em Flutter que conecta cidadãos a iniciativas sustentáveis em sua região. Através de uma interface intuitiva, o aplicativo mapeia pontos de coleta seletiva, parques ecológicos e centros de descarte de e-lixo, promovendo um estilo de vida mais verde e consciente.

---

## ✨ Funcionalidades Principais

- **📍 Mapeamento Interativo:** Localização em tempo real de ecopontos e áreas verdes utilizando o `google_maps_flutter`.
- **🎮 Gamificação (EcoPontos):** Sistema de recompensas onde usuários ganham pontos ao realizar descartes corretos e interagir com a comunidade.
- **🤖 Eco IA:** Integração com o Google Gemini (IA Generativa) para fornecer dicas rápidas e motivacionais sobre sustentabilidade.
- **💬 Mural da Comunidade:** Espaço interativo para relatos e iniciativas locais, com consumo de dados via API REST.
- **🧭 Diagnóstico de Sensores:** Ferramenta integrada para verificar o funcionamento do acelerômetro, garantindo a precisão na navegação.

---

## 🛠️ Stack Tecnológica

| Tecnologia | Finalidade |
| :--- | :--- |
| **Flutter/Dart** | Desenvolvimento Cross-platform |
| **Provider** | Gerenciamento de estado reativo |
| **Google Gemini AI** | Inteligência Artificial para dicas sustentáveis |
| **Google Maps SDK** | Visualização geoespacial |
| **Sensors Plus** | Integração com hardware de movimento |
| **HTTP** | Consumo de APIs externas |

---

## 🚀 Como Começar

### Pré-requisitos
- Flutter SDK (>= 3.0.0).
- Uma chave de API do **Google Maps**.
- Uma chave de API do **Google AI Studio** (para o Gemini).

### Instalação

1.  **Clone o repositório:**
    ```bash
    git clone [link removido]
    ```
2.  **Instale as dependências:**
    ```bash
    flutter pub get
    ```
3.  **Configuração de chaves:**
    No arquivo `lib/main.dart`, substitua o valor da `apiKey` pela sua chave do Google AI Studio.
4.  **Execute o projeto:**
    ```bash
    flutter run
    ```

---

## 📂 Estrutura do Projeto

- `lib/main.dart`: Contém toda a lógica de estado (Provider), modelos de dados, e a interface do usuário.
- `pubspec.yaml`: Gerenciamento de dependências como `google_maps_flutter`, `google_generative_ai` e `sensors_plus`.
- `assets/images/ecoradar.PNG`: Logotipo oficial do projeto.

---

## 🧪 Testes

O projeto inclui testes de widgets para garantir a estabilidade das funcionalidades principais.
```bash
flutter test

