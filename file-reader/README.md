# East-SMP File Reader

This is a standalone file reader application designed to read and display HTML and PDF files from the East-SMP project.

## Features

- Read and display HTML pages from the East-SMP project
- View PDF documents (specifically ESS-rules.pdf)
- Responsive design that matches the East-SMP aesthetic
- File information display showing type and size
- Navigation between different project files

## Usage

1. Select a file from the dropdown menu
2. Click "Load File" to view its contents
3. The application will display either:
   - HTML content rendered directly in the browser
   - PDF documents using an embedded iframe
   - Text content for other file types

## Files

- `index.html` - Main application page
- All project files are accessed relative to this location

## Technical Notes

This standalone application uses relative paths to access project files and works independently of the main East-SMP site structure.