// New Project JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // Navigation functionality
    const menuToggle = document.querySelector('.menu-toggle');
    const siteNav = document.getElementById('siteNav');
    
    if (menuToggle && siteNav) {
        menuToggle.addEventListener('click', () => {
            const isExpanded = siteNav.getAttribute('class') === 'site-nav is-open';
            siteNav.setAttribute('class', isExpanded ? 'site-nav' : 'site-nav is-open');
            menuToggle.setAttribute('aria-expanded', !isExpanded);
        });
    }
    
    // Project-specific functionality would go here
    console.log('New project initialized');
});

// Function to demonstrate project structure
function demonstrateProject() {
    console.log('This is the new project directory structure');
    console.log('Current location: East-SMP/new-project/');
}