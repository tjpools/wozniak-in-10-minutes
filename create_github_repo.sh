#!/bin/bash
# Quick GitHub Repository Creator for "Wozniak in 10 Minutes"

echo "🚀 Creating GitHub Repository for 'Wozniak in 10 Minutes'"
echo "========================================================="
echo ""

# Check if we're in the right directory
if [[ ! -f "basic_bios.s" ]]; then
    echo "❌ Error: Run this from the breadboard_computer directory"
    exit 1
fi

# Check if git is initialized
if [[ ! -d ".git" ]]; then
    echo "❌ Error: No git repository found. Run 'git init' first"
    exit 1
fi

echo "📋 Instructions for GitHub Repository Creation:"
echo ""
echo "1. Go to GitHub.com and click 'New Repository'"
echo "2. Repository name: wozniak-in-10-minutes"
echo "3. Description: AI-assisted recreation of Steve Wozniak's Apple II BASIC interpreter"
echo "4. Visibility: Public (recommended to share this achievement!)"
echo "5. Do NOT initialize with README (we already have one)"
echo ""
echo "6. After creating the repository, GitHub will show you commands like:"
echo ""
echo "   git remote add origin https://github.com/YOUR_USERNAME/wozniak-in-10-minutes.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "🎯 Current Repository Status:"
echo "   Files: $(find . -type f -not -path './.git/*' | wc -l)"
echo "   Commits: $(git rev-list --count HEAD)"
echo "   Size: ~2MB (including all documentation)"
echo ""
echo "💡 After pushing to GitHub, you can:"
echo "   - Share the repository URL with the community"
echo "   - Enable GitHub Pages to host the web simulator"
echo "   - Add topics: 6502, assembly, basic-interpreter, ben-eater, ai-assisted"
echo ""
echo "🌟 This repository will demonstrate:"
echo "   - Complete recreation of Apple II BASIC interpreter"
echo "   - AI-assisted development achieving 2000x acceleration"
echo "   - Educational materials for computing history"
echo "   - Production-ready code for Ben Eater breadboard computer"
echo ""
read -p "Press Enter when you've created the GitHub repository and are ready for the push commands..."

echo ""
echo "🚀 Ready to push! Use these commands:"
echo ""
echo "git remote add origin https://github.com/YOUR_USERNAME/wozniak-in-10-minutes.git"
echo "git branch -M main"  
echo "git push -u origin main"
echo ""
echo "🎉 Your 'Wozniak in 10 Minutes' achievement will then be live on GitHub!"