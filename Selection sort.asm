	.data
filename: .asciiz "C:\\Mips\\lista.txt"   # nombre del archivo de entrada
buffer:   .space 200                      # espacio donde se lee el contenido
msg_err:  .asciiz "Error al abrir el archivo.\n"
msg_ok:   .asciiz "Archivo abierto correctamente.\n"
msg_cont: .asciiz "Contenido leído del archivo:\n"
msg_sep:  .asciiz "\nIngrese el separador que usa la lista: "
sep:      .space 1                        # almacena el separador

.align 2
vector:   .space 40                       # 10 enteros (4 bytes c/u)


	.text
main: 
	# --- ABRIR ARCHIVO ---
	la $a0, filename
	addi $a1, $zero, 0                  # Modo de apertura (0 = solo lectura)
    	addi $a2, $zero, 0                  
    	addi $v0, $zero, 13                 # Syscall 13 = abrir archivo
    	syscall 
    	add  $s0, $v0, $zero               # Guardar descriptor del archivo
    	
    	# --- MENSAJE DE ARCHIVO ABIERTO ---
    	la   $a0, msg_ok
    	addi $v0, $zero, 4
	syscall
    	
    	# --- LEER CONTENIDO DEL ARCHIVO ---
    	addi $v0, $zero, 14
    	add  $a0, $s0, $zero
    	la   $a1, buffer
    	addi $a2, $zero, 200
    	syscall
    	
    	# --- MOSTRAR EL CONTENIDO LEÍDO ---
    	la   $a0, msg_cont
    	addi $v0, $zero, 4
    	syscall
    	
    	la   $a0, buffer
    	addi $v0, $zero, 4
    	syscall
    	
    	# --- CERRAR ARCHIVO ---
    	addi $v0, $zero, 16
    	add  $a0, $s0, $zero
    	syscall
    	
    	# --- PEDIR SEPARADOR ---
    	la   $a0, msg_sep
    	addi $v0, $zero, 4
    	syscall

    	addi $v0, $zero, 12      # Leer un carácter (syscall 12)
    	syscall
    	sb   $v0, sep            # Guardar el separador ingresado

	# --- salto de línea después de leer separador ---
   	li   $a0, 10             # código ASCII del salto de línea '\n'
	li   $v0, 11             # syscall para imprimir un carácter
	syscall
          # Guardar el separador ingresado
    	
   	 # --- CONVERTIR BUFFER A VECTOR ---
    	la   $t0, buffer       # puntero al inicio del buffer
    	la   $t1, vector       # puntero al inicio del vector
    	lb   $t2, sep          # separador ingresado
    	addi $t3, $zero, 0     # acumulador para número actual
    	addi $t4, $zero, 0     # contador de elementos

convertir_loop:
    	lb   $t5, 0($t0)       # leer un caracter
    	beq  $t5, $zero, fin_convertir   # si es fin de cadena -> terminar

    	beq  $t5, $t2, guardar_numero    # si es separador -> guardar número

    	# si el caracter es un dígito ('0'..'9')
    	addi $t6, $zero, 48              # '0'
    	blt  $t5, $t6, siguiente_char
    	addi $t6, $zero, 57              # '9'
    	bgt  $t5, $t6, siguiente_char

    	# convertir caracter a número y acumular
    	addi $t5, $t5, -48               # char -> dígito (ASCII - '0')
    	sll  $t7, $t3, 3                 # num * 8
    	sll  $t8, $t3, 1                 # num * 2
    	add  $t3, $t7, $t8               # num = num*10
    	add  $t3, $t3, $t5               # num += dígito
    	j    siguiente_char

guardar_numero:
    	sw   $t3, 0($t1)                 # guardar número en vector
    	addi $t1, $t1, 4                 # avanzar posición del vector
    	addi $t4, $t4, 1                 # contar número
    	addi $t3, $zero, 0               # reiniciar acumulador
    	j    siguiente_char

siguiente_char:
    	addi $t0, $t0, 1                 # siguiente caracter
    	j    convertir_loop

fin_convertir:
    	# guardar último número si hay alguno pendiente
    	beq  $t3, $zero, fin_parseo
    	sw   $t3, 0($t1)
    	addi $t4, $t4, 1

fin_parseo:
    	add  $s1, $t4, $zero     # guardar cantidad de números
    
    	# --- LLAMAR AL ORDENAMIENTO ---
    	add  $t4, $s1, $zero
    	jal selection_sort

    	# --- MOSTRAR VECTOR ORDENADO ---
    	la   $t1, vector
    	add  $t4, $s1, $zero

mostrar_ordenado:
    	beq  $t4, $zero, fin_mostrar    # si no hay elementos, salir
    	lw   $a0, 0($t1)                # cargar número
    	addi $v0, $zero, 1              # syscall imprimir entero
    	syscall

    	addi $t4, $t4, -1               # restar contador
   	beq  $t4, $zero, fin_mostrar    # si era el último, no imprimir separador

    	lb   $a0, sep                   # cargar el separador ingresado
    	addi $v0, $zero, 11             # syscall imprimir carácter
    	syscall

    	addi $t1, $t1, 4                # avanzar al siguiente número
    	j    mostrar_ordenado           # repetir

fin_mostrar:
    	# salto de línea final
    	addi $a0, $zero, 10             # '\n'
    	addi $v0, $zero, 11             # syscall imprimir carácter
    	syscall

    	j    fin_programa




	#--- ORDENAMIENTO SELECCION---
selection_sort:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# --- Inicialización de registros ---
    	la   $t2, vector        # Base del vector
    	add  $t3, $s1, $zero    # usar tamaño real
    	addi $t0, $zero, 0      # i = 0

	# ---------- Bucle externo ----------
outer_loop:
    	slt  $t8, $t0, $t3      
    	beq  $t8, $zero, end_sort  

    	add  $t5, $t0, $zero     # min = i
    	addi $t1, $t0, 1         # j = i + 1

	# ---------- Bucle interno ----------
inner_loop:
    	slt  $t8, $t1, $t3
   	beq  $t8, $zero, swap_step

    	sll  $t7, $t1, 2         
    	add  $t7, $t7, $t2
    	lw   $t6, 0($t7)

    	sll  $t7, $t5, 2         
    	add  $t7, $t7, $t2
    	lw   $t4, 0($t7)

    	slt  $t8, $t6, $t4       
    	beq  $t8, $zero, next_j  
    	add  $t5, $t1, $zero     

next_j:
    	addi $t1, $t1, 1
    	j    inner_loop

swap_step:
    	beq  $t5, $t0, next_i

    	sll  $t7, $t0, 2
    	add  $t7, $t7, $t2
    	lw   $t6, 0($t7)

    	sll  $t7, $t5, 2
    	add  $t7, $t7, $t2
    	lw   $t4, 0($t7)

    	sll  $t7, $t5, 2
    	add  $t7, $t7, $t2
    	sw   $t6, 0($t7)

    	sll  $t7, $t0, 2
    	add  $t7, $t7, $t2
    	sw   $t4, 0($t7)

next_i:
    	addi $t0, $t0, 1
    	j    outer_loop

end_sort:
    	lw   $ra, 0($sp)
    	addi $sp, $sp, 4
    	jr   $ra


fin_programa:
    	addi $v0, $zero, 10
    	syscall


	# --- BLOQUE DE ERROR ---
error_open:
    	la   $a0, msg_err
    	addi $v0, $zero, 4
    	syscall
    	addi $v0, $zero, 10
    	syscall



