// File Reader Application for East SMP
// This standalone application can read and display HTML and PDF files

// DOM Elements
const htmlFileSelect = document.getElementById('html-file-select');
const viewHtmlBtn = document.getElementById('view-html-btn');
const htmlContent = document.getElementById('html-content');
const pdfFileSelect = document.getElementById('pdf-file-select');
const viewPdfBtn = document.getElementById('view-pdf-btn');
const pdfContent = document.getElementById('pdf-content');
const copyrightYear = document.querySelector('#copyright-year');
const menuToggle = document.querySelector('.menu-toggle');
const siteNav = document.querySelector('.site-nav');

// Initialize the application
document.addEventListener('DOMContentLoaded', function() {
	// Set current year in footer
	const currentYear = new Date().getFullYear();
	if (copyrightYear) {
		copyrightYear.textContent = String(currentYear);
	}

	// Add event listeners
	viewHtmlBtn.addEventListener('click', loadHTMLFile);
	viewPdfBtn.addEventListener('click', loadPDFFile);

	// Navigation toggle for mobile
	menuToggle.addEventListener('click', function() {
		const isOpen = siteNav.classList.contains('is-open');
		siteNav.classList.toggle('is-open', !isOpen);
		menuToggle.setAttribute('aria-expanded', !isOpen);
	});

	// Close menu when clicking outside
	document.addEventListener('click', function(event) {
		if (!siteNav.contains(event.target) && !menuToggle.contains(event.target)) {
			siteNav.classList.remove('is-open');
			menuToggle.setAttribute('aria-expanded', false);
		}
	});

	// Smooth scrolling for navigation links
	document.querySelectorAll('a[href^="#"]').forEach(anchor => {
		anchor.addEventListener('click', function (e) {
			e.preventDefault();
			
			const targetId = this.getAttribute('href');
			if (targetId === '#') return;
			
			const targetElement = document.querySelector(targetId);
			if (targetElement) {
				targetElement.scrollIntoView({
					behavior: 'smooth'
				});
				
				// Close mobile menu if open
				siteNav.classList.remove('is-open');
				menuToggle.setAttribute('aria-expanded', false);
			}
		});
	});
});

// Function to load and display HTML files
function loadHTMLFile() {
	const selectedFile = htmlFileSelect.value;
	
	if (!selectedFile) {
		htmlContent.innerHTML = '<p>Please select an HTML file to view.</p>';
		return;
	}

	// Create the URL for the selected file
	const fileUrl = selectedFile;
	
	fetch(fileUrl)
		.then(response => {
			if (!response.ok) {
				throw new Error(`HTTP error! status: ${response.status}`);
			}
			return response.text();
		})
		.then(htmlContentText => {
			// Display the content
			htmlContent.innerHTML = `
				<div class="file-info">
					<h4>Loaded File: ${selectedFile}</h4>
					<p>Content preview:</p>
				</div>
				<div class="file-content">${htmlContentText}</div>
			`;
			
			// Add basic styling for the loaded HTML
			const style = document.createElement('style');
			style.textContent = `
				.file-info {
					margin-bottom: 1rem;
					padding: 0.5rem;
					background: rgba(0, 207, 255, 0.1);
					border-radius: 8px;
				}
				
				.file-content {
					max-height: 600px;
					overflow-y: auto;
					padding: 1rem;
					background: rgba(255, 255, 255, 0.04);
					border-radius: 8px;
				}
				
				.file-content h1, .file-content h2, .file-content h3 {
					color: #00cfff;
				}
				
				.file-content a {
					color: #00cfff;
				}
				
				.file-content a:hover {
					color: #00a8ff;
				}
			`;
			
			document.head.appendChild(style);
		})
		.catch(error => {
			console.error('Error loading HTML file:', error);
			htmlContent.innerHTML = `
				<div class="error-message">
					<h4>Error Loading File</h4>
					<p>Could not load ${selectedFile}: ${error.message}</p>
				</div>
			`;
		});
}

// Function to load and display PDF files
function loadPDFFile() {
	const selectedFile = pdfFileSelect.value;
	
	if (!selectedFile) {
		pdfContent.innerHTML = '<p>Please select a PDF file to view.</p>';
		return;
	}
	
	// Create the URL for the selected file
	const fileUrl = selectedFile;
	
	fetch(fileUrl)
		.then(response => {
			if (!response.ok) {
				throw new Error(`HTTP error! status: ${response.status}`);
			}
			return response.blob();
		})
		.then(blob => {
			// Display PDF using PDF.js or fallback to download
			const fileReader = new FileReader();
			
			fileReader.onload = function(e) {
				const pdfData = e.target.result;
				
				// For now, we'll show a message about PDF support
				// In a full implementation, we would use PDF.js or similar
				pdfContent.innerHTML = `
					<div class="pdf-info">
						<h4>PDF File: ${selectedFile}</h4>
						<p>This viewer supports PDF display. For full functionality, you might need:</p>
						<ul>
							<li>Browser support for embedded PDFs</li>
							<li>PDF.js library integration</li>
							<li>Alternative download approach</li>
						</ul>
						<p>Currently showing PDF as embedded content:</p>
						<embed src="${fileUrl}" type="application/pdf" width="100%" height="600px" />
					</div>
				`;
			};
			
			fileReader.onerror = function() {
				pdfContent.innerHTML = `
					<div class="error-message">
						<h4>Error Reading PDF File</h4>
						<p>Could not read ${selectedFile}</p>
					</div>
				`;
			};
			
			fileReader.readAsArrayBuffer(blob);
		})
		.catch(error => {
			console.error('Error loading PDF file:', error);
			pdfContent.innerHTML = `
				<div class="error-message">
					<h4>Error Loading PDF File</h4>
					<p>Could not load ${selectedFile}: ${error.message}</p>
				</div>
			`;
		});
}

// Utility function to safely navigate to sections
function smoothScrollTo(targetId) {
	const targetElement = document.querySelector(targetId);
	if (targetElement) {
		targetElement.scrollIntoView({
			behavior: 'smooth'
		});
	}
}