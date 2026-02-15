.model tiny
.code
org 100h

VIDEOSEG equ 0b800h

Start:  call Main

	mov ax, 4c00h	; Exit
	int 21h

;-------------------------------------------------------------------------------------------
Main	proc
	mov ax, VIDEOSEG
	mov es, ax 	; Use ES to access video memory

	call ReadStr
	push cx	; String length --> Stack

	mov bx, 8*160 + 80	; BX = string center address on screen
	call SetStrAddress
	push bx	; String address on screen --> Stack

	sub bx, 160*2 + 16
	mov di, bx	; DI = Frame address on screen
	call WriteFrame

	mov si, 82h
	pop bx
	pop cx
	call WriteStr

	ret
	endp

;-------------------------------------------------------------------------------------------
;Write number of symbols in console (without space) to CX
;Entry: -
;Exit: 	CX = Number of symbols in console (without space)
;-------------------------------------------------------------------------------------------
ReadStr 	proc
		mov cl, ds:[80h]	; CL = number of symbols in console
		cmp cl, 0
		je IfEmptyFrame
		dec cl			; skip space
IfEmptyFrame:	xor ch, ch

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write word's address on the screen to BX
;Entry: BX = String center address on the screen
;Exit: 	BX = Word's video memory address
;Destr: CX
;-------------------------------------------------------------------------------------------
SetStrAddress	proc
		and cl, 254	; CL & 11111110
		sub bx, cx

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write frame on the screen
;Entry: DI = Frame address on screen, BX = Frame address on screen
;Exit: 	-
;Destr: AX, BX
;-------------------------------------------------------------------------------------------
WriteFrame	proc
		call WriteTopLine

		mov bx, di	; BX is now frame address
		mov cx, 3 	; Set number of lines
		call WritePillars

		mov bx, di
		add bx, 160*4 	; BX = Bottom line of frame address
		call WriteBottomLine

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write top horizontal line of frame on screen
;Entry: BX = Frame address on screen
;Exit: 	SI = Number of horizontal symbols in frame string, CX = 0
;Destr: AX, BX
;-------------------------------------------------------------------------------------------
WriteTopLine    proc
		mov al, 0c9h
		mov ah, 1bh
		mov es:[bx], ax ; Write top left symbol of frame
		add bx, 2

		add cx, 14
		mov si, cx	; SI = number of horizontal symbols in frame string

TopLine:        mov es: byte ptr[bx], 0cdh	; Write horizontal symbols cycle
		mov es: byte ptr[bx+1], 1bh
		add bx, 2
		loop TopLine

		mov al, 0bbh
		mov ah, 1bh
		mov es:[bx], ax ; Write top right symbol of frame

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write pillars of frame and fill frame
;Entry: BX = Frame address on screen, SI = Number of horizontal symbols in frame string
;Exit: 	SI = Number of horizontal symbols in frame string, CX = 0
;Destr: AX, BX
;-------------------------------------------------------------------------------------------
WritePillars   	proc

Pillars:	push si
		add bx, 160	; BX = New string address
		push bx
		mov es: byte ptr[bx], 0bah
		mov es: byte ptr[bx+1], 1bh	; Write first pillar's symbol in string
		add bx, 2

FillScreen: 	mov es: byte ptr[bx+1], 1bh
    		add bx, 2
		dec si
		cmp si, 0
		jg FillScreen

		mov es: byte ptr[bx], 0bah
		mov es: byte ptr[bx+1], 1bh ; Write second pillar's symbol in string

		pop bx
		pop si
		loop Pillars

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write bottom horizontal line of frame on screen
;Entry: BX = Bottom line of frame address
;Exit: 	SI = Number of horizontal symbols in frame string, CX = 0
;Destr: AX, BX
;-------------------------------------------------------------------------------------------
WriteBottomLine proc
		mov al, 0c8h
		mov es:[bx], ax
		add bx, 2

		mov cx, si

BottomLine:     mov es: byte ptr[bx], 0cdh
		mov es: byte ptr[bx+1], 1bh
		add bx, 2
		loop BottomLine

		mov al, 0bch
		mov ah, 1bh
		mov es:[bx], ax

		ret
		endp

;-------------------------------------------------------------------------------------------
;Write console string on screen
;Entry: BX = String address on screen, CX = String length, SI = First console argument offset
;Exit: 	SI = Last console argument offset + 1, CX = 0
;Destr: AX, BX
;-------------------------------------------------------------------------------------------
WriteStr        proc
		
		cmp cx, 0
		je IfEmpty

WriteStrCycle:	mov al, ds:[si]
		mov ah, 1eh
		mov es:[bx], ax
		add si, 1;
		add bx, 2
		loop WriteStrCycle

IfEmpty:	ret
		endp
;-------------------------------------------------------------------------------------------

end	Start
