# Convenções da API REST — PrintMoney

## Prefixo e versionamento

Todos os endpoints seguem o prefixo `/api/v1`.

## Formato das respostas JSON

### Sucesso

```json
{
  "success": true,
  "data": { ... }
}
```

### Erro

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed.",
    "details": [
      { "path": "message", "message": "message cannot be empty" }
    ]
  }
}
```

## Códigos HTTP adotados

| Código | Uso |
| --- | --- |
| `200 OK` | Leitura ou ação concluída com sucesso |
| `201 Created` | Recurso criado |
| `204 No Content` | Eliminação ou operação sem corpo de resposta |
| `400 Bad Request` | Erro de validação ou JSON inválido |
| `401 Unauthorized` | Token ausente, inválido ou expirado |
| `403 Forbidden` | Utilizador autenticado sem permissões |
| `404 Not Found` | Rota ou recurso inexistente |
| `409 Conflict` | Conflito de estado/unicidade |
| `500 Internal Server Error` | Erro inesperado no servidor |
| `503 Service Unavailable` | Dependência crítica indisponível (ex.: base de dados) |

## Endpoints iniciais (infraestrutura)

### `GET /api/v1/health`
Verifica o estado da API e da ligação à base de dados.

### `POST /api/v1/health/echo`
Valida um payload JSON `{ "message": "ping" }` com Zod e devolve o eco com timestamp.
