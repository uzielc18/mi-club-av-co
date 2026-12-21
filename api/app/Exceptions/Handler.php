<?php

namespace App\Exceptions;

use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Database\QueryException;
use Illuminate\Validation\ValidationException;
use Laravel\Lumen\Exceptions\Handler as ExceptionHandler;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Throwable;

class Handler extends ExceptionHandler
{
    /**
     * A list of the exception types that should not be reported.
     *
     * @var array
     */
    protected $dontReport = [
        AuthorizationException::class,
        HttpExceptionInterface::class,
        ModelNotFoundException::class,
        ValidationException::class,
    ];

    /**
     * Report or log an exception.
     */
    public function report(Throwable $e)
    {
        parent::report($e);
    }

    /**
     * Render an exception into an HTTP response (siempre JSON).
     */
    public function render($request, Throwable $e)
    {
        if ($e instanceof ValidationException) {
            return response()->json([
                'message' => 'Los datos enviados no son válidos.',
                'errors' => $e->errors(),
            ], 422);
        }

        if ($e instanceof ModelNotFoundException || $e instanceof NotFoundHttpException) {
            return response()->json(['message' => 'Recurso no encontrado.'], 404);
        }

        if ($e instanceof AuthorizationException) {
            return response()->json(['message' => $e->getMessage() ?: 'No autorizado.'], 403);
        }

        if ($e instanceof HttpExceptionInterface) {
            return response()->json([
                'message' => $e->getMessage() ?: 'Error de petición.',
            ], $e->getStatusCode());
        }

        if ($e instanceof QueryException && $this->isForeignKeyViolation($e)) {
            return response()->json([
                'message' => 'No se puede eliminar: el registro tiene elementos asociados.',
            ], 409);
        }

        return parent::render($request, $e);
    }

    private function isForeignKeyViolation(QueryException $e): bool
    {
        // Postgres: SQLSTATE 23503 · SQLite: SQLSTATE 23000 con "FOREIGN KEY".
        return str_contains($e->getMessage(), '23503')
            || str_contains($e->getMessage(), 'FOREIGN KEY constraint failed');
    }
}
