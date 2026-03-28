from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Task
from .serializers import TaskSerializer


class TaskListCreateView(APIView):
    """
    GET  /api/tasks/   → Listar todas las tareas
    POST /api/tasks/   → Crear una nueva tarea
    """

    def get(self, request):
        tasks = Task.objects.all()
        serializer = TaskSerializer(tasks, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request):
        serializer = TaskSerializer(data=request.data)

        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        serializer.save()
        return Response(serializer.data, status=status.HTTP_201_CREATED)


class TaskDetailView(APIView):
    """
    GET    /api/tasks/{id}/   → Obtener una tarea específica
    PUT    /api/tasks/{id}/   → Actualizar una tarea completa
    DELETE /api/tasks/{id}/   → Eliminar una tarea
    """

    def get_task(self, pk):
        """Método auxiliar para buscar la tarea o retornar None."""
        try:
            return Task.objects.get(pk=pk)
        except Task.DoesNotExist:
            return None

    def get(self, request, pk):
        task = self.get_task(pk)

        if task is None:
            return Response(
                {"error": "Tarea no encontrada"}, status=status.HTTP_404_NOT_FOUND
            )

        serializer = TaskSerializer(task)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def put(self, request, pk):
        task = self.get_task(pk)

        if task is None:
            return Response(
                {"error": "Tarea no encontrada"}, status=status.HTTP_404_NOT_FOUND
            )

        serializer = TaskSerializer(task, data=request.data)

        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        serializer.save()
        return Response(serializer.data, status=status.HTTP_200_OK)

    def delete(self, request, pk):
        task = self.get_task(pk)

        if task is None:
            return Response(
                {"error": "Tarea no encontrada"}, status=status.HTTP_404_NOT_FOUND
            )

        task.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
