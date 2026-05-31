# Prompt Optimizer / Input Polishing Assistant

This skill provides prompt optimization and input polishing capabilities for improving the quality and effectiveness of prompts and inputs.

## Overview

The Prompt Optimizer is designed to help users create better prompts for AI systems by analyzing and suggesting improvements to their input text. It focuses on clarity, structure, and effectiveness.

## Features

- **Prompt Analysis**: Evaluates prompts for common issues and suggests improvements
- **Input Polishing**: Refines text for better readability and structure
- **Optimization Suggestions**: Provides actionable recommendations for better results
- **Easy Integration**: Simple API for integration into various applications

## Installation

```bash
cd /root/.openclaw/workspace/skills/prompt-optimizer
npm install
```

## Usage

```javascript
const PromptOptimizer = require('./index.js');
const optimizer = new PromptOptimizer();

// Analyze a prompt
const analysis = optimizer.analyzePrompt("How to make coffee");
console.log(analysis);

// Optimize a prompt
const optimized = optimizer.optimizePrompt("How to make coffee");
console.log(optimized);

// Polish input text
const polished = optimizer.polishInput("this is a test   with   extra   spaces");
console.log(polished);
```

## Methods

### `analyzePrompt(prompt)`
Analyzes a prompt and returns suggestions for improvement.

### `optimizePrompt(prompt)`
Returns an optimized version of the prompt.

### `polishInput(text)`
Polishes input text for better readability.

## Implementation Details

The optimizer uses several heuristics to evaluate prompts:
1. Length assessment
2. Structure analysis
3. Clarity indicators
4. Common formatting issues

## Future Enhancements

- Machine learning-based optimization
- Model-specific tuning
- Interactive optimization interface
- Advanced NLP techniques for deeper analysis