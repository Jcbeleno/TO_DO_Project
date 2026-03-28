import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { TaskService } from '../../services/task.service';
import { Task } from '../../models/task.model';

@Component({
  selector: 'app-task-list',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './task-list.component.html',
  styleUrls: ['./task-list.component.css'],
})
export class TaskListComponent implements OnInit {
  tasks: Task[] = [];
  createForm: FormGroup;
  editForm: FormGroup;

  editingTask: Task | null = null;
  errorMessage: string = '';
  isLoading: boolean = false;

  constructor(
    private taskService: TaskService,
    private fb: FormBuilder
  ) {
    this.createForm = this.fb.group({
      title: ['', [Validators.required, Validators.maxLength(200)]],
      description: [''],
    });

    this.editForm = this.fb.group({
      title: ['', [Validators.required, Validators.maxLength(200)]],
      description: [''],
      completed: [false],
    });
  }

  ngOnInit(): void {
    this.loadTasks();
  }

  loadTasks(): void {
    this.isLoading = true;
    this.taskService.getTasks().subscribe({
      next: (tasks) => {
        this.tasks = tasks;
        this.isLoading = false;
      },
      error: (err) => {
        this.errorMessage = 'Error al cargar las tareas. ¿Está el backend corriendo?';
        this.isLoading = false;
        console.error('GET /api/tasks/ failed:', err);
      },
    });
  }

  onCreateTask(): void {
    if (this.createForm.invalid) return;

    const taskData = {
      title: this.createForm.value.title.trim(),
      description: this.createForm.value.description?.trim() || '',
    };

    this.taskService.createTask(taskData).subscribe({
      next: (newTask) => {
        this.tasks.unshift(newTask);
        this.createForm.reset();
        this.errorMessage = '';
      },
      error: (err) => {
        this.errorMessage = 'Error al crear la tarea.';
        console.error('POST /api/tasks/ failed:', err);
      },
    });
  }

  toggleCompleted(task: Task): void {
    const updated = {
      title: task.title,
      description: task.description,
      completed: !task.completed,
    };

    this.taskService.updateTask(task.id, updated).subscribe({
      next: (updatedTask) => {
        const index = this.tasks.findIndex((t) => t.id === task.id);
        if (index !== -1) this.tasks[index] = updatedTask;
      },
      error: (err) => {
        this.errorMessage = 'Error al actualizar la tarea.';
        console.error(`PUT /api/tasks/${task.id}/ failed:`, err);
      },
    });
  }

  deleteTask(task: Task): void {
    if (!confirm(`¿Eliminar "${task.title}"?`)) return;

    this.taskService.deleteTask(task.id).subscribe({
      next: () => {
        this.tasks = this.tasks.filter((t) => t.id !== task.id);
      },
      error: (err) => {
        this.errorMessage = 'Error al eliminar la tarea.';
        console.error(`DELETE /api/tasks/${task.id}/ failed:`, err);
      },
    });
  }

  openEdit(task: Task): void {
    this.editingTask = task;
    this.editForm.setValue({
      title: task.title,
      description: task.description,
      completed: task.completed,
    });
  }

  cancelEdit(): void {
    this.editingTask = null;
    this.editForm.reset();
  }

  onSaveEdit(): void {
    if (this.editForm.invalid || !this.editingTask) return;

    const updated = {
      title: this.editForm.value.title.trim(),
      description: this.editForm.value.description?.trim() || '',
      completed: this.editForm.value.completed,
    };

    this.taskService.updateTask(this.editingTask.id, updated).subscribe({
      next: (updatedTask) => {
        const index = this.tasks.findIndex((t) => t.id === this.editingTask!.id);
        if (index !== -1) this.tasks[index] = updatedTask;
        this.editingTask = null;
        this.editForm.reset();
        this.errorMessage = '';
      },
      error: (err) => {
        this.errorMessage = 'Error al guardar los cambios.';
        console.error(`PUT /api/tasks/${this.editingTask!.id}/ failed:`, err);
      },
    });
  }

  get pendingTasks(): Task[] {
    return this.tasks.filter((t) => !t.completed);
  }

  get completedTasks(): Task[] {
    return this.tasks.filter((t) => t.completed);
  }
}
