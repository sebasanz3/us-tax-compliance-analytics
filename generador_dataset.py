import pandas as pd
import numpy as np
import random
from datetime import datetime, timedelta

# 1. Configuración inicial
num_registros = 5000
np.random.seed(42) # Para que los resultados sean reproducibles

# Listas de opciones
formularios = ['1040', '1065', '1120']
complejidad = ['Baja', 'Media', 'Alta']
deadlines = [datetime(2026, 3, 3), datetime(2026, 4, 15)]

# 2. Generación de datos base
data = {
    'ID_Cliente': [f'CL-{str(i).zfill(5)}' for i in range(1, num_registros + 1)],
    'Tipo_Formulario': np.random.choice(formularios, num_registros, p=[0.5, 0.3, 0.2]),
    'Nivel_Complejidad': np.random.choice(complejidad, num_registros, p=[0.4, 0.4, 0.2]),
    'Errores_Detectados': np.random.poisson(lam=1.5, size=num_registros) # Distribución realista de errores
}

df = pd.DataFrame(data)

# 3. Lógica de fechas (Simulando el flujo de trabajo real)
def generar_fechas(row):
    # Asignar deadline lógico según el formulario
    deadline = deadlines[0] if row['Tipo_Formulario'] == '1065' else deadlines[1]
    
    # Fecha de recepción (entre 10 y 60 días antes del deadline)
    dias_antes_recepcion = random.randint(10, 60)
    recepcion = deadline - timedelta(days=dias_antes_recepcion)
    
    # Tiempo de preparación (depende de la complejidad)
    dias_prep = random.randint(1, 3) if row['Nivel_Complejidad'] == 'Baja' else random.randint(3, 10)
    preparacion = recepcion + timedelta(days=dias_prep)
    
    # Tiempo de revisión (depende de los errores)
    dias_rev = random.randint(1, 2) + row['Errores_Detectados']
    revision = preparacion + timedelta(days=dias_rev)
    
    # Presentación final (usualmente poco después de la revisión)
    presentacion = revision + timedelta(days=random.randint(0, 2))
    
    return pd.Series([recepcion, preparacion, revision, presentacion, deadline])

df[['Fecha_Recepcion_Documentos', 'Fecha_Fin_Preparacion', 'Fecha_Fin_Revision', 'Fecha_Presentacion_Final', 'Deadline_Regulatorio']] = df.apply(generar_fechas, axis=1)

# 4. Inyección intencional de "ruido" (Para practicar limpieza de datos)
# Simular que el 5% de los clientes aún no tienen el proceso terminado (Nulos en Presentación)
idx_nulos = df.sample(frac=0.05).index
df.loc[idx_nulos, 'Fecha_Presentacion_Final'] = np.nan

# Simular algunos errores de sistema donde la revisión aparece ANTES que la preparación
idx_errores_fecha = df.sample(frac=0.02).index
df.loc[idx_errores_fecha, 'Fecha_Fin_Revision'] = df.loc[idx_errores_fecha, 'Fecha_Fin_Preparacion'] - timedelta(days=5)

# Convertir fechas a formato string estándar YYYY-MM-DD para exportar
columnas_fechas = ['Fecha_Recepcion_Documentos', 'Fecha_Fin_Preparacion', 'Fecha_Fin_Revision', 'Fecha_Presentacion_Final', 'Deadline_Regulatorio']
for col in columnas_fechas:
    df[col] = pd.to_datetime(df[col]).dt.strftime('%Y-%m-%d')

# 5. Exportar el dataset a CSV
nombre_archivo = 'C:/Users/sebas/Documents/Proyectos/Analisis financiero impositivo US/dataset_cumplimiento_fiscal.csv'
df.to_csv(nombre_archivo, index=False)

print(f"¡Éxito! Se ha generado el archivo '{nombre_archivo}' con {num_registros} registros.")
print("Aquí tienes una vista previa de los primeros 5 registros con sus columnas:")
print(df.head())


