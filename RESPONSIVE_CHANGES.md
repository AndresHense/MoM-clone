# Resumen de Cambios para Responsividad

## Cambios Realizados:

### 1. project.godot
- Modo de stretch cambiado de "viewport" a "canvas_items"
- Aspecto configurado como "expand" para permitir cualquier proporción
- Ventana marcada como redimensionable

### 2. node_2d.tscn
- TileMapLayer: Posición cambiada de (865, 465) a (0, 0)
- Camera2D: Posición inicial ajustada y modo de anclaje configurado

### 3. node_2d.gd
- Implementada función `_setup_camera()` que:
  - Calcula el zoom basado en el tamaño de la ventana
  - Ajusta la cámara al centro del viewport
  - Reduce el zoom cuando la ventana crece para mostrar más mapa
  - Maneja el evento de redimensionamiento

## Cómo Probar:

1. Ejecuta el juego en Godot
2. Maximiza la ventana o arrastra para hacerla más grande
3. Deberías ver:
   - Más tiles del mapa visibles (sin barras negras)
   - El popup manteniendo su proporción del 50%
   - Los botones estirándose para llenar el espacio

## Si sigue habiendo problemas:

Verifica que:
1. El modo stretch en Proyecto > Configuración del Proyecto > Display > Window esté en "canvas_items"
2. No haya límites de tamaño máximo configurados
3. La cámara tenga el script actualizado

## Comando para probar:

```bash
cd /home/andy/Documents/godot/hexa-2 && ./godot.x86_64
```

Luego maximiza la ventana y verifica que se vean más tiles del mapa.