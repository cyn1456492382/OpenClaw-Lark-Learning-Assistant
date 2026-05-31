/**
 * Prompt Optimizer / Input Polishing Assistant
 * Core implementation file
 */

class PromptOptimizer {
  constructor() {
    this.name = "Prompt Optimizer";
    this.version = "1.0.0";
  }

  /**
   * Analyze a prompt for optimization opportunities
   * @param {string} prompt - The input prompt to analyze
   * @returns {object} Analysis results with suggestions
   */
  analyzePrompt(prompt) {
    const analysis = {
      originalPrompt: prompt,
      suggestions: [],
      improvements: [],
      score: 0
    };

    // Check for common issues
    if (prompt.length < 10) {
      analysis.suggestions.push("Prompt is very short. Consider adding more detail.");
      analysis.score -= 10;
    }

    if (!prompt.trim().endsWith('?') && !prompt.toLowerCase().startsWith('please') && !prompt.toLowerCase().startsWith('can you')) {
      analysis.suggestions.push("Consider adding a question mark or polite request phrasing for better clarity.");
      analysis.score -= 5;
    }

    if (prompt.includes('and') && prompt.split('and').length > 3) {
      analysis.suggestions.push("Multiple 'and' clauses may reduce clarity. Consider breaking into separate instructions.");
      analysis.score -= 15;
    }

    // Basic scoring
    analysis.score = Math.max(0, Math.min(100, 100 - Math.abs(analysis.score)));

    return analysis;
  }

  /**
   * Optimize a prompt for better results
   * @param {string} prompt - The input prompt to optimize
   * @returns {string} Optimized prompt
   */
  optimizePrompt(prompt) {
    let optimized = prompt.trim();

    // Add question mark if needed
    if (!optimized.endsWith('?') && !optimized.toLowerCase().startsWith('please') && !optimized.toLowerCase().startsWith('can you')) {
      if (optimized.endsWith('.')) {
        optimized = optimized.slice(0, -1) + '?';
      } else if (optimized.length > 0) {
        optimized += '?';
      }
    }

    // Improve structure for better clarity
    if (optimized.split('and').length > 3) {
      // Break into separate lines for complex prompts
      const parts = optimized.split('and');
      optimized = parts.join('\n- ');
    }

    return optimized;
  }

  /**
   * Polish input text for improved readability
   * @param {string} text - The input text to polish
   * @returns {string} Polished text
   */
  polishInput(text) {
    let polished = text.trim();

    // Remove extra whitespace
    polished = polished.replace(/\s+/g, ' ');

    // Ensure proper sentence endings
    if (!polished.endsWith('.') && !polished.endsWith('?') && !polished.endsWith('!')) {
      polished += '.';
    }

    return polished;
  }
}

// Export the class
module.exports = PromptOptimizer;